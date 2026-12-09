//! Multi-call shim for upstream zig (docs/19 §6a.3 option B, Windows).
//!
//! CMake and the build scripts want one executable per tool, and on Windows
//! a .cmd wrapper is not one. build.bat compiles this file with the upstream
//! zig and copies it as zig-cc.exe, zig-c++.exe, zig-ar.exe, zig-ranlib.exe
//! and zig-rc.exe next to zig.exe. The tool is the part of the shim's own
//! name after "zig-" (extension removed). The shim runs `<dir>\zig <tool>`.
//!
//! For cc and c++ only, like the unix sh shim:
//!   - "-mcpu=baseline" is prepended unless an -mcpu=/-march= argument is given;
//!   - "-target $ZIG_SHIM_TARGET" is prepended unless a target is given and
//!     ZIG_SHIM_TARGET is set.
//!   - "-fno-sanitize=undefined" is always prepended (zig cc's UBSan traps in
//!     unoptimized compiles; rzig and libs-zig-pixi's zig-toolchain do the same),
//!     so a later -fsanitize= from the caller still wins.
//!   - "-s" on Windows link lines (reproducible PE timestamps / debug GUID);
//!   - "-Xclang -object-file-name=<-o basename>" on Windows compile lines;
//!   - "-ffile-prefix-map=<dir>=<fixed>" for $SRC_DIR (-> /usr/src/$PKG_NAME),
//!     $PREFIX (-> /opt/prefix) and $BUILD_PREFIX (-> /opt/build-prefix), in
//!     the backslash and the forward-slash spelling: reproducible builds
//!     (docs/10 2026-12-07), like the unix sh shim.
//! The child's exit code is returned.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const io = init.io;

    const args = try init.minimal.args.toSlice(arena);
    if (args.len == 0) std.process.fatal("zig-shim: no argv[0]", .{});

    const self_path = try std.process.executablePathAlloc(io, arena);
    const dir = std.fs.path.dirname(self_path) orelse ".";
    var base = std.fs.path.basename(self_path);
    if (std.mem.lastIndexOfScalar(u8, base, '.')) |dot| base = base[0..dot];
    const tool = if (std.mem.startsWith(u8, base, "zig-")) base[4..] else base;

    const zig_name = if (@import("builtin").os.tag == .windows) "zig.exe" else "zig";
    const zig = try std.fs.path.join(arena, &.{ dir, zig_name });

    const is_cc = std.mem.eql(u8, tool, "cc") or std.mem.eql(u8, tool, "c++");
    var want_cpu = is_cc;
    var want_tgt = is_cc;
    for (args[1..]) |a| {
        if (std.mem.startsWith(u8, a, "-mcpu=") or std.mem.startsWith(u8, a, "-march=")) want_cpu = false;
        if (std.mem.eql(u8, a, "-target") or std.mem.startsWith(u8, a, "--target=") or
            std.mem.startsWith(u8, a, "-target=")) want_tgt = false;
    }
    const shim_target = init.environ_map.get("ZIG_SHIM_TARGET");
    if (shim_target == null or shim_target.?.len == 0) want_tgt = false;

    var argv: std.ArrayList([]const u8) = .empty;
    try argv.append(arena, zig);
    try argv.append(arena, tool);
    if (want_tgt) {
        try argv.append(arena, "-target");
        try argv.append(arena, shim_target.?);
    }
    if (is_cc) try argv.append(arena, "-fno-sanitize=undefined");
    if (want_cpu) try argv.append(arena, "-mcpu=baseline");
    // Windows link lines get -s (docs/10 2026-12-08): unstripped, zig's PE
    // linker writes a different COFF / debug-directory timestamp and debug
    // GUID on every link, so two builds of the same objects differed;
    // stripped, the output is the same bytes. Linux uses -Wl,--strip-debug
    // and macOS -Wl,-S for the same reason (build.sh).
    if (is_cc) {
        var link = true;
        for (args[1..]) |a| {
            if (std.mem.eql(u8, a, "-c") or std.mem.eql(u8, a, "-S") or std.mem.eql(u8, a, "-E") or
                std.mem.eql(u8, a, "-M") or std.mem.eql(u8, a, "-MM") or std.mem.eql(u8, a, "-fsyntax-only")) link = false;
        }
        const tp = init.environ_map.get("target_platform") orelse "";
        if (link and std.mem.startsWith(u8, tp, "win-")) try argv.append(arena, "-s");
        // Windows compile lines: zig compiles into its cache and keeps that
        // path (…/.zig-global-cache/tmp/<hash>-x.obj, the hash following the
        // host's paths) in the object's CodeView S_OBJNAME, even at -g0;
        // -ffile-prefix-map does not reach it. Name it after the -o
        // basename instead (docs/10 2026-12-08).
        if (!link and std.mem.startsWith(u8, tp, "win-")) {
            var out: ?[]const u8 = null;
            var i: usize = 1;
            while (i < args.len) : (i += 1) {
                const a = args[i];
                if (std.mem.eql(u8, a, "-o") and i + 1 < args.len) {
                    out = args[i + 1];
                } else if (std.mem.startsWith(u8, a, "-o") and a.len > 2) {
                    out = a[2..];
                }
            }
            if (out) |o| {
                const b = std.fs.path.basenameWindows(o);
                try argv.append(arena, "-Xclang");
                try argv.append(arena, try std.fmt.allocPrint(arena, "-object-file-name={s}", .{b}));
            }
        }
    }
    if (is_cc) {
        const pkg = init.environ_map.get("PKG_NAME") orelse "pkg";
        const maps = [_][2][]const u8{
            .{ "SRC_DIR", try std.fmt.allocPrint(arena, "/usr/src/{s}", .{pkg}) },
            .{ "PREFIX", "/opt/prefix" },
            .{ "BUILD_PREFIX", "/opt/build-prefix" },
        };
        for (maps) |m| {
            const from = init.environ_map.get(m[0]) orelse continue;
            if (from.len == 0) continue;
            const fwd = try std.mem.replaceOwned(u8, arena, from, "\\", "/");
            try argv.append(arena, try std.fmt.allocPrint(arena, "-ffile-prefix-map={s}={s}", .{ from, m[1] }));
            if (!std.mem.eql(u8, fwd, from))
                try argv.append(arena, try std.fmt.allocPrint(arena, "-ffile-prefix-map={s}={s}", .{ fwd, m[1] }));
        }
    }
    for (args[1..]) |a| try argv.append(arena, a);

    var child = try std.process.spawn(io, .{ .argv = argv.items });
    const term = try child.wait(io);
    switch (term) {
        .exited => |code| std.process.exit(code),
        else => std.process.exit(1),
    }
}
