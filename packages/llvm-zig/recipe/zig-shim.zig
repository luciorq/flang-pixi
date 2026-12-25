//! Multi-call shim for upstream zig, on every platform (decision 5a,
//! 2026-12-24; docs/19 §6a.3 option B).
//!
//! CMake and the build scripts want one executable per tool. build.sh and
//! build.bat compile this file with the upstream zig, together with the
//! vendored zig-toolchain-core (module `ztc`, recipe source
//! `zig-toolchain-core/`), and copy it once per tool: zig-cc, zig-c++,
//! zig-ar, zig-ranlib, zig-libtool (unix, in $SRC_DIR/zig-shims) and
//! zig-cc.exe, zig-c++.exe, zig-ar.exe, zig-ranlib.exe, zig-rc.exe
//! (Windows, next to zig.exe). The tool is the part of the shim's own name
//! after "zig-" (extension removed). The shim runs `$ZIG <tool> ...`, or the
//! zig in its own directory when ZIG is unset. Nothing of it ships: the
//! packages carry this source in info/recipe only.
//!
//! cc and c++ (the words below are added in front of the caller's):
//!   - "-target $ZIG_SHIM_TARGET" unless the caller gives a target. For a
//!     query (-dumpversion, -dumpmachine, -v, -###, -print-*, no input file)
//!     the target is core's `query_words.target`: a linux target loses its
//!     glibc floor, which clang rejects on a query (register M-21).
//!   - "-fno-sanitize=undefined" (zig cc's UBSan traps in unoptimized
//!     compiles would leave __ubsan_* references in our static archives;
//!     rzig and libs-zig-pixi's zig-toolchain pass the same default), so a
//!     later -fsanitize= of the caller's still wins.
//!   - "-mcpu=baseline" unless the caller gives -mcpu= or -march=.
//!   - "-ffile-prefix-map=<dir>=<fixed>" for $SRC_DIR (-> /usr/src/<pkg>,
//!     <pkg> = $ZIG_SHIM_PKG or $PKG_NAME), $PREFIX (-> /opt/prefix) and
//!     $BUILD_PREFIX (-> /opt/build-prefix), in the backslash and the
//!     forward-slash spelling: reproducible builds (docs/10 2026-12-07).
//!   - link lines (no -c, -S, -E, -M, -MM or -fsyntax-only, and not a
//!     query, ZT-176): "-Wl,--strip-debug" on linux (zig compiles glibc's
//!     start files itself, outside these flags, and their debug info
//!     records the build directory), "-Wl,-S" on macOS (zig's Mach-O UUID
//!     hashes the debug map, the input objects' paths), "-s" on Windows
//!     (zig's PE linker writes a new timestamp and debug GUID every link).
//!   - compile lines: on macOS "-Xclang -target-sdk-version=<floor>"
//!     (<floor> = $ZIG_SHIM_SDK_VERSION, else $MACOSX_DEPLOYMENT_TARGET,
//!     else 11.0; CMake passes -isysroot <host SDK>, whose version clang
//!     writes into LC_BUILD_VERSION); on Windows "-Xclang -object-file-name=<-o
//!     basename>" (zig keeps its cache path in CodeView S_OBJNAME).
//!   - a conda-form macOS target (*-apple-darwin*, what
//!     CMAKE_*_COMPILER_TARGET carries for compiler-rt) becomes
//!     $ZIG_SHIM_TARGET, the zig form that keeps the deployment floor.
//!   - --exclude-libs (MLIR's runtime libs, linux) is dropped in the three
//!     spellings CMake emits: zig rejects it, conda's zig dropped it. Not
//!     on Windows, where the earlier shim passed it on.
//!   - a macOS dylib link with -fuse-ld=lld goes to
//!     $ZIG_SHIM_DIR/zig-ld64-dylib (ld64.lld, as conda's zig does).
//!   The words come in the order the earlier shims used (the unix bash
//!   shim, the Windows shim), so the packages keep their bytes.
//! ar: the operation word gets D, ranlib gets -D (deterministic archives;
//!   LLVM's default on Darwin is real timestamps and uids).
//! libtool (CMAKE_LIBTOOL on macOS): `-static -o out objs` as
//!   `zig ar qcsD --format=darwin out objs`.
//! Any other tool (rc) runs as given. The child's exit code is returned.
const std = @import("std");
const ztc = @import("ztc");
const mem = std.mem;

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const io = init.io;
    const env = init.environ_map;

    const args = try init.minimal.args.toSlice(arena);
    if (args.len == 0) std.process.fatal("zig-shim: no argv[0]", .{});
    const in = args[1..];

    const self_path = try std.process.executablePathAlloc(io, arena);
    const dir = std.fs.path.dirname(self_path) orelse ".";
    var base = std.fs.path.basename(self_path);
    if (mem.lastIndexOfScalar(u8, base, '.')) |dot| base = base[0..dot];
    const tool = if (mem.startsWith(u8, base, "zig-")) base[4..] else base;

    const zig_name = if (@import("builtin").os.tag == .windows) "zig.exe" else "zig";
    const zig = nonEmpty(env.get("ZIG")) orelse try std.fs.path.join(arena, &.{ dir, zig_name });

    var argv: std.ArrayList([]const u8) = .empty;
    try argv.append(arena, zig);

    if (mem.eql(u8, tool, "cc") or mem.eql(u8, tool, "c++")) {
        try argv.append(arena, tool);
        if (try ccWords(arena, env, in, &argv)) |ld64| {
            return run(io, ld64);
        }
    } else if (mem.eql(u8, tool, "ar")) {
        try argv.append(arena, "ar");
        if (in.len > 0 and in[0].len > 0 and in[0][0] != '-' and mem.indexOfScalar(u8, in[0], 'U') == null) {
            try argv.append(arena, try mem.concat(arena, u8, &.{ in[0], "D" }));
            try argv.appendSlice(arena, in[1..]);
        } else try argv.appendSlice(arena, in);
    } else if (mem.eql(u8, tool, "ranlib")) {
        try argv.append(arena, "ranlib");
        try argv.append(arena, "-D");
        try argv.appendSlice(arena, in);
    } else if (mem.eql(u8, tool, "libtool")) {
        var out: ?[]const u8 = null;
        var objs: std.ArrayList([]const u8) = .empty;
        var i: usize = 0;
        while (i < in.len) : (i += 1) {
            const a = in[i];
            if (mem.eql(u8, a, "-static") or mem.eql(u8, a, "-no_warning_for_no_symbols")) continue;
            if (mem.eql(u8, a, "-V")) {
                try std.Io.File.stdout().writeStreamingAll(io, "flang-pixi zig-libtool (zig ar, deterministic)\n");
                std.process.exit(0);
            }
            if (mem.eql(u8, a, "-o")) {
                i += 1;
                out = if (i < in.len) in[i] else "";
                continue;
            }
            try objs.append(arena, a);
        }
        const o = nonEmpty(out) orelse {
            try std.Io.File.stderr().writeStreamingAll(io, "zig-libtool: no -o\n");
            std.process.exit(1);
        };
        std.Io.Dir.cwd().deleteFile(io, o) catch |e| switch (e) {
            error.FileNotFound => {},
            else => return e,
        };
        try argv.appendSlice(arena, &.{ "ar", "qcsD", "--format=darwin", o });
        try argv.appendSlice(arena, objs.items);
    } else {
        try argv.append(arena, tool);
        try argv.appendSlice(arena, in);
    }
    return run(io, argv.items);
}

/// Appends zig cc's words for `in` to `argv`. Returns the command line for
/// zig-ld64-dylib instead when the call is a macOS dylib link with lld.
fn ccWords(arena: mem.Allocator, env: *const std.process.Environ.Map, in: []const []const u8, argv: *std.ArrayList([]const u8)) !?[]const []const u8 {
    const shim_target = nonEmpty(env.get("ZIG_SHIM_TARGET"));
    const tp = env.get("target_platform") orelse "";
    const windows = mem.startsWith(u8, tp, "win-");

    // the caller's words, filtered
    var words: std.ArrayList([]const u8) = .empty;
    var cpu = true;
    var tgt = false;
    var lld = false;
    var dylib = false;
    var compile = false;
    var nxt = false;
    var drop: usize = 0;
    for (in) |a0| {
        var a = a0;
        if (drop > 0) {
            drop -= 1;
            continue;
        }
        if (nxt) {
            nxt = false;
            if (shim_target != null and mem.indexOf(u8, a, "-apple-darwin") != null) a = shim_target.?;
            try words.append(arena, a);
            continue;
        }
        if (mem.startsWith(u8, a, "-mcpu=") or mem.startsWith(u8, a, "-march=")) {
            cpu = false;
        } else if (mem.eql(u8, a, "-fuse-ld=lld")) {
            lld = true;
        } else if (mem.eql(u8, a, "-dynamiclib") or mem.eql(u8, a, "-shared")) {
            dylib = true;
        } else if (oneOf(a, &.{ "-c", "-S", "-E", "-M", "-MM", "-fsyntax-only" })) {
            compile = true;
        } else if (!windows and (mem.startsWith(u8, a, "-Wl,--exclude-libs,") or mem.startsWith(u8, a, "-Wl,-exclude-libs,"))) {
            continue;
        } else if (!windows and (mem.eql(u8, a, "--exclude-libs") or mem.eql(u8, a, "-exclude-libs"))) {
            if (words.items.len > 0 and mem.eql(u8, words.items[words.items.len - 1], "-Xlinker")) _ = words.pop();
            drop = 2;
            continue;
        } else if (mem.eql(u8, a, "-target")) {
            tgt = true;
            nxt = true;
        } else if (mem.startsWith(u8, a, "--target=") or mem.startsWith(u8, a, "-target=")) {
            tgt = true;
            if (shim_target != null and mem.indexOf(u8, a, "-apple-darwin") != null)
                a = try mem.concat(arena, u8, &.{ "--target=", shim_target.? });
        }
        try words.append(arena, a);
    }

    if (lld and dylib and shim_target != null and mem.indexOf(u8, shim_target.?, "-macos.") != null) {
        const shim_dir = nonEmpty(env.get("ZIG_SHIM_DIR")) orelse std.process.fatal("zig-shim: ZIG_SHIM_DIR unset", .{});
        var l: std.ArrayList([]const u8) = .empty;
        try l.append(arena, try std.fs.path.join(arena, &.{ shim_dir, "zig-ld64-dylib" }));
        try l.appendSlice(arena, words.items);
        return l.items;
    }

    const query = ztc.query_words.isQuery(words.items);
    const link = !compile and !query;
    const target: ?[]const u8 = if (tgt) null else if (shim_target) |t| ztc.query_words.target(t, words.items) else null;

    const pkg = nonEmpty(env.get("ZIG_SHIM_PKG")) orelse env.get("PKG_NAME") orelse "pkg";
    var maps: std.ArrayList([]const u8) = .empty;
    const fixed = [_][2][]const u8{
        .{ "SRC_DIR", try std.fmt.allocPrint(arena, "/usr/src/{s}", .{pkg}) },
        .{ "PREFIX", "/opt/prefix" },
        .{ "BUILD_PREFIX", "/opt/build-prefix" },
    };
    for (fixed) |m| {
        const from = nonEmpty(env.get(m[0])) orelse continue;
        try maps.append(arena, try std.fmt.allocPrint(arena, "-ffile-prefix-map={s}={s}", .{ from, m[1] }));
        const fwd = try mem.replaceOwned(u8, arena, from, "\\", "/");
        if (!mem.eql(u8, fwd, from))
            try maps.append(arena, try std.fmt.allocPrint(arena, "-ffile-prefix-map={s}={s}", .{ fwd, m[1] }));
    }

    if (windows) {
        // the Windows shim's order
        if (target) |t| try argv.appendSlice(arena, &.{ "-target", t });
        try argv.append(arena, "-fno-sanitize=undefined");
        if (cpu) try argv.append(arena, "-mcpu=baseline");
        if (link) try argv.append(arena, "-s");
        if (compile) if (outBase(words.items)) |b| {
            try argv.append(arena, "-Xclang");
            try argv.append(arena, try std.fmt.allocPrint(arena, "-object-file-name={s}", .{b}));
        };
        try argv.appendSlice(arena, maps.items);
    } else {
        // the unix bash shim's order
        try argv.append(arena, "-fno-sanitize=undefined");
        try argv.appendSlice(arena, maps.items);
        if (link and mem.startsWith(u8, tp, "linux-")) try argv.append(arena, "-Wl,--strip-debug");
        if (link and mem.startsWith(u8, tp, "osx-")) try argv.append(arena, "-Wl,-S");
        if (compile and mem.startsWith(u8, tp, "osx-")) {
            const floor = nonEmpty(env.get("ZIG_SHIM_SDK_VERSION")) orelse
                nonEmpty(env.get("MACOSX_DEPLOYMENT_TARGET")) orelse "11.0";
            try argv.append(arena, "-Xclang");
            try argv.append(arena, try std.fmt.allocPrint(arena, "-target-sdk-version={s}", .{floor}));
        }
        if (cpu) try argv.append(arena, "-mcpu=baseline");
        if (target) |t| try argv.appendSlice(arena, &.{ "-target", t });
    }
    try argv.appendSlice(arena, words.items);
    return null;
}

/// The basename of the last -o value (-o x or -ox), Windows separators.
fn outBase(words: []const []const u8) ?[]const u8 {
    var out: ?[]const u8 = null;
    var i: usize = 0;
    while (i < words.len) : (i += 1) {
        const a = words[i];
        if (mem.eql(u8, a, "-o") and i + 1 < words.len) {
            out = words[i + 1];
        } else if (mem.startsWith(u8, a, "-o") and a.len > 2) {
            out = a[2..];
        }
    }
    return if (out) |o| std.fs.path.basenameWindows(o) else null;
}

fn oneOf(a: []const u8, set: []const []const u8) bool {
    for (set) |s| if (mem.eql(u8, a, s)) return true;
    return false;
}

fn nonEmpty(s: ?[]const u8) ?[]const u8 {
    const v = s orelse return null;
    return if (v.len == 0) null else v;
}

fn run(io: std.Io, argv: []const []const u8) !void {
    var child = try std.process.spawn(io, .{ .argv = argv });
    const term = try child.wait(io);
    switch (term) {
        .exited => |code| std.process.exit(code),
        else => std.process.exit(1),
    }
}
