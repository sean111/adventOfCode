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

main :: proc() {
    result := day1("data/data.txt")
    fmt.printf("Total: %d\n", result)
}

day1 :: proc(filename: string) -> int {
    file, err := os.open(filename)
    if err != nil {
        fmt.eprintf("Error opening file %s", filename)
        return 0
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
        fmt.printf("Line: %d\n", line.number)

        if val, ok := numbers[line.number]; ok {
            line.count = val + 1
        } else {
            line.count = 1
        }

        numbers[line.number] = line.count

        fmt.printf("\ttmpVal: %d\n", line.count)

        // Check if tmpVal is higher then values in topNumbers
        topNumbers = checkTopNumber(line, topNumbers)

        if err == .EOF {
            break
        }

    }

    fmt.println("Debug....")
    fmt.printf("Numbers:\n%v\n", numbers)
    fmt.printf("Top Numbers:\n%v\n", topNumbers)

    total := 1
    for number, count in topNumbers {
        total *= number
    }

    return total
}

checkTopNumber :: proc(line: Entry, topNumbers: map[int]int) -> map[int]int {
    result := topNumbers
    result[line.number] = line.count
    if len(result) > 3 {
        temp := make([]Entry, len(result))
        defer delete(temp)

        i := 0
        for k,v in result {
            temp[i] = Entry{number = k, count = v}
            i += 1
        }

        slice.sort_by(temp, proc(a, b: Entry) -> bool {
            return a.count > b.count
        })

        i = 0
        delete(result)
        result = map[int]int{}
        for t in temp {
            if i > 2 {
                break
            }
            result[t.number] = t.count
            i += 1
        }

    }
    return result
}


@(test)
test_day1 :: proc(t: ^testing.T) {
    result := day1("data/test.txt")
    testing.expect_value(t, result, 186276)
}