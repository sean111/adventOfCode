package day1

import "core:fmt"
import "core:os"
import "core:testing"
import "core:bufio"
import "core:slice"
import "core:strconv"
import "core:strings"

Entry :: struct {
    number: int,
    count: int
}

Result :: struct {
    part1: int,
    part2: int
}

main :: proc() {
    result := day1("data/data.txt")
    fmt.printf("Total: %d\n", result)
}

day1 :: proc(filename: string) -> Result {
    file, err := os.open(filename)
    if err != nil {
        fmt.eprintf("Error opening file %s", filename)
        return {}
    }
    defer os.close(file)

    reader: bufio.Reader
    bufio.reader_init(&reader, os.to_stream(file))
    defer bufio.reader_destroy(&reader)

    topNumbers : map[int]int
    defer delete(topNumbers)
    numbers := map[int]int{}
    defer delete(numbers)

    for {
        line :Entry
        lineTmp, err := bufio.reader_read_string(&reader, '\n')
        defer delete(lineTmp)
        if err != nil && err != .EOF {
            fmt.eprintf("Error reading file: %v\n", err)
            break
        }

        if err == .EOF && len(lineTmp) == 0 {
            break
        }

        line.number, _ = strconv.parse_int(strings.trim_space(lineTmp))

        if val, ok := numbers[line.number]; ok {
            line.count = val + 1
        } else {
            line.count = 1
        }

        numbers[line.number] = line.count

        if err == .EOF {
            break
        }

    }

    sortedData := sortEntries(numbers)
    res := Result{}

    total := 1
    for entry in sortedData[:3] {
        total *= entry.number
    }
    res.part1 = total

    total = 1
    for entry in sortedData[len(numbers)-3:] {
        total *= entry.number
    }

    res.part2 = total

    return res
}

sortEntries :: proc(entries: map[int]int) -> []Entry {
    temp := make([]Entry, len(entries))
//    defer delete(temp)
    i := 0
    for k, v in entries {
        temp[i] = Entry{number = k, count = v}
        i += 1
    }

    slice.sort_by(temp, proc(a, b: Entry) -> bool {
        return a.count > b.count
    })
    return temp
}


@(test)
test_day1 :: proc(t: ^testing.T) {
    result := day1("data/test.txt")
    testing.expect_value(t, result.part1, 186276)
    testing.expect_value(t, result.part2, 193050)
}