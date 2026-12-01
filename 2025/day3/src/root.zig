const std = @import("std");

pub fn findLargest(input: []const u8) i32 {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var largest: u32 = 0;
    for (input, 0..) |firstNumber, firstIndex| {
        for (input, 0..) |secondNumber, secondIndex| {
            if (firstIndex == secondIndex) {
                continue;
            }
            const tmpString = try std.fmt.allocPrint(allocator, "{s}{s}", .{firstNumber, secondNumber});
            defer allocator.free(tmpString);
            const value = try stringToInt(tmpString);
            if (value > largest) {
                largest = value;
            }
        }
    }
    return largest;
}

pub fn stringToInt(input: []const u8) !u64 {
    return std.fmt.parseInt(u64, input, 10);
}

test "test findLargest" {
    const result = findLargest("987654321111111");
    try std.testing.expectEqual(98, result);
}