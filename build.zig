const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // Create the patterns module first
    const patterns_mod = b.addModule("patterns", .{
        .root_source_file = b.path("src/patterns.zig"),
        .target = target,
    });

    // Create the conway module that will be used by the executable
    const conway_mod = b.addModule("conway", .{
        .root_source_file = b.path("src/conway.zig"),
        .target = target,
        .imports = &.{
            .{ .name = "patterns", .module = patterns_mod },
        },
    });

    const raylib_dep = b.dependency("raylib_zig", .{
        .target = target,
        .optimize = optimize,
    });

    const raylib = raylib_dep.module("raylib"); // main raylib module
    const raygui = raylib_dep.module("raygui"); // raygui module
    const raylib_artifact = raylib_dep.artifact("raylib"); // raylib C library

    const exe = b.addExecutable(.{
        .name = "convay_bitmap",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "conway", .module = conway_mod },
                .{ .name = "raylib", .module = raylib },
                .{ .name = "raygui", .module = raygui },
            },
        }),
    });

    b.installArtifact(exe);
    exe.root_module.linkLibrary(raylib_artifact);

    const run_step = b.step("run", "Run the app");
    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);
    run_cmd.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    // Test the executable's root module
    const exe_tests = b.addTest(.{
        .root_module = exe.root_module,
    });

    const run_exe_tests = b.addRunArtifact(exe_tests);

    // Test the patterns module
    const patterns_tests_mod = b.createModule(.{
        .root_source_file = b.path("src/patterns_test.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "conway", .module = conway_mod },
            .{ .name = "patterns", .module = patterns_mod },
        },
    });
    const patterns_tests = b.addTest(.{
        .root_module = patterns_tests_mod,
    });

    const run_patterns_tests = b.addRunArtifact(patterns_tests);

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_exe_tests.step);
    test_step.dependOn(&run_patterns_tests.step);
}
