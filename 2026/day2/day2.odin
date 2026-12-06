package day2

import "core:fmt"
import "core:os"
import "core:testing"
import "core:bufio"

WAYPOINTS :: []rune{'r', 'o', 'y', 'g', 'b', 'v'}



main :: proc() {
    data, err := read_data("./data/data.txt")
    if err != nil {
        fmt.eprintf("Error: %v\n", err)
    }
    res: int
    res, err = walk(data, 'r')
    if err != nil {
        fmt.eprintf("Error: %v\n", err)
    }
    fmt.printf("Result: %d\n", res)
}

read_data :: proc(file: string) -> (string, os.Error) {
    file, err := os.open(file)
    if err != nil {
        return "", err
    }
    defer os.close(file)

    reader: bufio.Reader
    bufio.reader_init(&reader, os.to_stream(file))
    defer bufio.reader_destroy(&reader)
    text: string
    text, err = bufio.reader_read_string(&reader, '\n', context.allocator)
    if err != nil && err != .EOF {
        return "", err
    }
    return text, nil
}

walk :: proc(data: string, start: rune) -> (int, os.Error) {
    startPos, _ := str_pos(start, WAYPOINTS)
    counter := 0
    total := 0
    current := 0
    for char in data {
        tmp := 0
        charPos, _ := str_pos(char, WAYPOINTS)
        tmp = distance(current, charPos)
        current = charPos
        total += tmp
    }
    return total, nil
}

distance :: proc(current: int, target: int) -> int {
    if target < current {
        return (len(WAYPOINTS) - current) + target
    } else if target > current {
        return target - current
    } else {
        return len(WAYPOINTS)
    }
}

str_pos :: proc(needle: rune, haystack: []rune) -> (int, string) {
    for char, index in haystack {
        if char == needle {
            return index, ""
        }
    }
    return 0,"error: needle not found in haystack"
}

@(test)
str_pos_test :: proc(t: ^testing.T) {
    result := 0
    result, _ = str_pos('r', WAYPOINTS)
    testing.expect_value(t, result, 0)
    result, _ = str_pos('g', WAYPOINTS)
    testing.expect_value(t, result, 3)
    result, _ = str_pos('v', WAYPOINTS)
    testing.expect_value(t, result, 5)
}

@(test)
part1_tests :: proc(t: ^testing.T) {
    result: int
    result, _ = walk("roygbv", 'r')
    testing.expect_value(t, result, 11)
    result, _ = walk("vbgyor", 'r')
    testing.expect_value(t, result, 30)
    result, _ = walk("vvvvvv", 'r')
    testing.expect_value(t, result, 35)
}