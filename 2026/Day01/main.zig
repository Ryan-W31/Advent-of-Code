const std = @import("std");

// Set to true to run both parts against sample.txt.
const use_sample = false;
const input1 = @embedFile(if (use_sample) "sample.txt" else "input1.txt");
const input2 = @embedFile(if (use_sample) "sample.txt" else "input2.txt");

pub fn main() !void {
    var gpa: std.heap.DebugAllocator(.{}) = .init;
    defer _ = gpa.deinit();

    const allocator = gpa.allocator();

    const GreaterSortContext = struct {
        values: []const u32,

        pub fn lessThan(ctx: @This(), a: usize, b: usize) bool {
            return ctx.values[a] > ctx.values[b];
        }
    };

    const LesserSortContext = struct {
        values: []const u32,

        pub fn lessThan(ctx: @This(), a: usize, b: usize) bool {
            return ctx.values[a] < ctx.values[b];
        }
    };

    std.debug.print("Part 1: {d}\n", .{try part1(allocator, GreaterSortContext, input1)});
    std.debug.print("Part 2: {d}\n", .{try part2(allocator, LesserSortContext, input2)});
}

fn part1(allocator: std.mem.Allocator, comptime SortContext: type, input: []const u8) !i64 {
    var lines = std.mem.tokenizeAny(u8, input, "\r\n");

    var map: std.AutoArrayHashMapUnmanaged(u32, u32) = .{};
    defer map.deinit(allocator);

    while (lines.next()) |line| {
        const i = try std.fmt.parseInt(u32, line, 10);

        const entry = try map.getOrPut(allocator, i);

        if (entry.found_existing) {
            entry.value_ptr.* += 1;
        } else {
            entry.value_ptr.* = 1;
        }
    }

    map.sort(SortContext{ .values = map.values() });

    var total: i64 = 1;

    for (map.keys(), 0..) |key, index| {
        if (index >= 3) break;
        total *= key;
    }

    return total;
}

fn part2(allocator: std.mem.Allocator, comptime SortContext: type, input: []const u8) !i64 {
    var lines = std.mem.tokenizeAny(u8, input, "\r\n");

    var map: std.AutoArrayHashMapUnmanaged(u32, u32) = .{};
    defer map.deinit(allocator);

    while (lines.next()) |line| {
        const i = try std.fmt.parseInt(u32, line, 10);

        const entry = try map.getOrPut(allocator, i);

        if (entry.found_existing) {
            entry.value_ptr.* += 1;
        } else {
            entry.value_ptr.* = 1;
        }
    }

    map.sort(SortContext{ .values = map.values() });

    var total: i64 = 1;

    for (map.keys(), 0..) |key, index| {
        if (index >= 3) break;
        total *= key;
    }

    return total;
}
