const std = @import("std");

// Set to true to run both parts against sample.txt.
const use_sample = false;
const input1 = @embedFile(if (use_sample) "sample.txt" else "input1.txt");
const input2 = @embedFile(if (use_sample) "sample.txt" else "input2.txt");

pub fn main() !void {
    const allocator = std.heap.page_allocator;

    std.debug.print("Part 1: {d}\n", .{try part1(allocator, input1)});
    std.debug.print("Part 2: {d}\n", .{try part2(allocator, input2)});
}

fn split(allocator: std.mem.Allocator, input: []const u8, delimiter: u8) ![][]const u8 {
    var parts: std.ArrayList([]const u8) = .empty;
    defer parts.deinit(allocator);

    var it = std.mem.splitScalar(u8, input, delimiter);
    while (it.next()) |part| {
        try parts.append(allocator, part);
    }

    return parts.toOwnedSlice(allocator);
}

fn parseButton(button: []const u8, display: i64, isPart2: bool) !i64 {
    if (button.len < 3 or button[0] != '[' or button[button.len - 1] != ']') {
        return error.InvalidButton;
    }
    const op = button[1 .. button.len - 1];

    const next = switch (op[0]) {
        '*' => std.math.mul(i64, display, try std.fmt.parseInt(i64, op[1..], 10)),
        '/' => std.math.divFloor(i64, display, try std.fmt.parseInt(i64, op[1..], 10)),
        'b' => if (std.mem.eql(u8, op, "bksp")) @divTrunc(display, 10) else return error.InvalidButton,
        'o' => oct: {
            if (!std.mem.eql(u8, op, "oct")) return error.InvalidButton;

            var buf: [32]u8 = undefined;
            const digits = try std.fmt.bufPrint(&buf, "{o}", .{display});
            break :oct std.fmt.parseInt(i64, digits, 10);
        },
        '0'...'9' => append: {
            if (std.mem.cut(u8, op, "->")) |replacement| {
                const from, const to = replacement;
                break :append replaceDigits(display, from, to);
            }
            break :append appendDigits(display, op);
        },
        else => return error.InvalidButton,
    } catch |err| {
        if (isPart2 and err == error.Overflow) return display;
        return err;
    };

    return if (isPart2 and next > 9_999) display else next;
}

fn appendDigits(start: i64, digits: []const u8) !i64 {
    var value = start;
    for (digits) |byte| {
        const digit = try std.fmt.charToDigit(byte, 10);
        value = try std.math.add(i64, try std.math.mul(i64, value, 10), digit);
    }
    return value;
}

fn replaceDigits(display: i64, from: []const u8, to: []const u8) !i64 {
    var buf: [32]u8 = undefined;
    var digits: []const u8 = try std.fmt.bufPrint(&buf, "{d}", .{display});
    var value: i64 = 0;

    while (std.mem.cut(u8, digits, from)) |match| {
        const before, const after = match;
        value = try appendDigits(value, before);
        value = try appendDigits(value, to);
        digits = after;
    }
    return appendDigits(value, digits);
}

fn bfs(allocator: std.mem.Allocator, buttons: []const []const u8, isPart2: bool) !i64 {
    const State = struct { display: i64, presses: usize };
    var queue: std.ArrayList(State) = .empty;
    defer queue.deinit(allocator);

    var seen = std.AutoHashMap(i64, void).init(allocator);
    defer seen.deinit();

    try seen.put(0, {});
    try queue.append(allocator, .{ .display = 0, .presses = 0 });

    var sum: i64 = 0;
    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        const state = queue.items[head];
        if (!isPart2 and state.presses == 3) break;

        for (buttons) |button| {
            const next = try parseButton(button, state.display, isPart2);
            const entry = try seen.getOrPut(next);
            if (entry.found_existing) continue;

            sum = try std.math.add(i64, sum, next);
            try queue.append(allocator, .{ .display = next, .presses = state.presses + 1 });
        }
    }
    return sum;
}

fn part1(allocator: std.mem.Allocator, input: []const u8) !i64 {
    var buttons: std.ArrayList([]const u8) = .empty;
    defer buttons.deinit(allocator);

    var tokens = std.mem.tokenizeAny(u8, input, " \t\r\n");
    while (tokens.next()) |token| try buttons.append(allocator, token);

    return bfs(allocator, buttons.items, false);
}

fn part2(allocator: std.mem.Allocator, input: []const u8) !i64 {
    var buttons: std.ArrayList([]const u8) = .empty;
    defer buttons.deinit(allocator);

    var tokens = std.mem.tokenizeAny(u8, input, " \t\r\n");
    while (tokens.next()) |token| try buttons.append(allocator, token);

    return bfs(allocator, buttons.items, true);
}
