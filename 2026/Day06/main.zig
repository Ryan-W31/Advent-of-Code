const std = @import("std");

const Point = struct { x: i64, y: i64 };
const Rotation = struct { swapAxes: bool, flipX: bool, flipY: bool };

// Set to true to run both parts against sample.txt.
const use_sample = false;
const input = @embedFile(if (use_sample) "sample.txt" else "input1.txt");

const part2Config: struct { anchors: [3]Point, targetId: i64 } = .{
    .anchors = .{ .{ .x = 47, .y = 30 }, .{ .x = 29, .y = 59 }, .{ .x = 56, .y = 35 } },
    .targetId = 2026,
};

// I hate this code, I suggest you skip it lol
pub fn main() !void {
    const allocator = std.heap.page_allocator;
    var graph = try parseGraph(allocator, input);
    defer {
        var values = graph.valueIterator();
        while (values.next()) |neighbors| {
            neighbors.deinit(allocator);
        }
        graph.deinit();
    }

    std.debug.print("Part 1: {d}\n", .{try part1(allocator, graph)});
    const target = try part2(allocator, graph, part2Config);
    std.debug.print("Part 2: ({d}, {d})\n", .{ target.x, target.y });
}

fn parseGraph(allocator: std.mem.Allocator, text: []const u8) !std.AutoHashMap(i64, std.ArrayList(i64)) {
    var graph = std.AutoHashMap(i64, std.ArrayList(i64)).init(allocator);
    errdefer {
        var values = graph.valueIterator();
        while (values.next()) |neighbors| {
            neighbors.deinit(allocator);
        }
        graph.deinit();
    }

    var lines = std.mem.tokenizeAny(u8, text, "\r\n");
    while (lines.next()) |line| {
        var tokens = std.mem.tokenizeAny(u8, line, " -,");
        const key = try std.fmt.parseInt(i64, tokens.next() orelse return, 10);
        const start = try graph.getOrPut(key);
        if (!start.found_existing) start.value_ptr.* = .empty;

        while (tokens.next()) |token| {
            const neighbor = try std.fmt.parseInt(i64, token, 10);
            const entry = try graph.getOrPut(neighbor);
            if (!entry.found_existing) entry.value_ptr.* = .empty;

            try graph.getPtr(key).?.append(allocator, neighbor);
            try graph.getPtr(neighbor).?.append(allocator, key);
        }
    }
    return graph;
}

fn part1(allocator: std.mem.Allocator, graph: std.AutoHashMap(i64, std.ArrayList(i64))) !i64 {
    var boundary: std.ArrayList(i64) = .empty;
    defer boundary.deinit(allocator);

    var lights = graph.iterator();
    while (lights.next()) |light| {
        if (light.value_ptr.items.len < 4) {
            try boundary.append(allocator, light.key_ptr.*);
        }
    }

    var distances = try bfs(allocator, graph, boundary.items);
    defer distances.deinit();

    var deepestLight: ?i64 = null;
    var deepestDistance: i64 = -1;

    var entries = distances.iterator();
    while (entries.next()) |entry| {
        if (entry.value_ptr.* > deepestDistance) {
            deepestLight = entry.key_ptr.*;
            deepestDistance = entry.value_ptr.*;
        }
    }

    return deepestLight orelse error.EmptyGraph;
}

fn gridCorners(graph: std.AutoHashMap(i64, std.ArrayList(i64))) ![4]i64 {
    var corners: [4]i64 = undefined;
    var count: usize = 0;

    var lights = graph.iterator();
    while (lights.next()) |light| {
        if (light.value_ptr.items.len != 2) continue;

        if (count == corners.len) return error.InvalidCorners;

        corners[count] = light.key_ptr.*;
        count += 1;
    }

    if (count != corners.len) return error.InvalidCorners;

    return corners;
}

fn part2(allocator: std.mem.Allocator, graph: std.AutoHashMap(i64, std.ArrayList(i64)), config: struct { anchors: [3]Point, targetId: i64 }) !Point {
    const corners = try gridCorners(graph);
    var corner1Dists = try bfs(allocator, graph, &.{corners[0]});
    defer corner1Dists.deinit();

    var corner2 = corners[1];
    for (corners[2..]) |id| {
        if (corner1Dists.get(id).? < corner1Dists.get(corner2).?) corner2 = id;
    }
    var corner2Dists = try bfs(allocator, graph, &.{corner2});
    defer corner2Dists.deinit();

    const sideLength = corner1Dists.get(corner2).?;

    const anchorIds = [_]i64{ 1, 2, 3 };
    var localAnchors: [3]Point = undefined;
    for (anchorIds, &localAnchors) |id, *point| {
        point.* = rawPoint(corner1Dists.get(id).?, corner2Dists.get(id).?, sideLength);
    }

    const rotation = findRotation(localAnchors, config.anchors) orelse return error.NoMatchingRotation;

    const shift = transform(rotate(localAnchors[0], rotation), config.anchors[0]);

    const target = rawPoint(corner1Dists.get(config.targetId).?, corner2Dists.get(config.targetId).?, sideLength);
    const orientedTarget = rotate(target, rotation);

    return .{ .x = orientedTarget.x + shift.x, .y = orientedTarget.y + shift.y };
}

fn rawPoint(leftDistance: i64, rightDistance: i64, side: i64) Point {
    const x = @divFloor(leftDistance - rightDistance + side, 2);
    return .{ .x = x, .y = leftDistance - x };
}

fn transform(from: Point, to: Point) Point {
    return .{ .x = to.x - from.x, .y = to.y - from.y };
}

fn rotate(point: Point, rotation: Rotation) Point {
    const x = if (rotation.swapAxes) point.y else point.x;
    const y = if (rotation.swapAxes) point.x else point.y;
    return .{
        .x = if (rotation.flipX) -x else x,
        .y = if (rotation.flipY) -y else y,
    };
}

fn findRotation(local: [3]Point, expected: [3]Point) ?Rotation {
    const local12 = transform(local[0], local[1]);
    const local13 = transform(local[0], local[2]);

    const expected12 = transform(expected[0], expected[1]);
    const expected13 = transform(expected[0], expected[2]);

    const choices = [_]bool{ false, true };

    for (choices) |swapAxes| {
        for (choices) |flipX| {
            for (choices) |flipY| {
                const candidate = Rotation{ .swapAxes = swapAxes, .flipX = flipX, .flipY = flipY };
                if (std.meta.eql(rotate(local12, candidate), expected12) and
                    std.meta.eql(rotate(local13, candidate), expected13)) return candidate;
            }
        }
    }
    return null;
}

fn bfs(allocator: std.mem.Allocator, graph: std.AutoHashMap(i64, std.ArrayList(i64)), starts: []const i64) !std.AutoHashMap(i64, i64) {
    var queue: std.ArrayList(i64) = .empty;
    defer queue.deinit(allocator);

    var distances = std.AutoHashMap(i64, i64).init(allocator);
    errdefer distances.deinit();

    try queue.appendSlice(allocator, starts);
    for (starts) |id| try distances.put(id, 0);

    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        const lightId = queue.items[head];
        const distance = distances.get(lightId).?;
        for (graph.get(lightId).?.items) |id| {
            const entry = try distances.getOrPut(id);
            if (entry.found_existing) continue;

            entry.value_ptr.* = distance + 1;
            try queue.append(allocator, id);
        }
    }
    return distances;
}
