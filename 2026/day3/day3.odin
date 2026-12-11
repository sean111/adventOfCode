package day3

import "core:bufio"
import "core:fmt"
import "core:os"
import "core:terminal/ansi"
import "core:testing"

Map :: struct {
	Data:   [dynamic]rune,
	Height: int,
	Width:  int,
}

Point :: struct {
	Column: int,
	Row:    int,
}

BOLD_ON :: ansi.CSI + ansi.BOLD + ansi.SGR
BOLD_OFF :: ansi.CSI + ansi.RESET + ansi.SGR

main :: proc() {
	data := read_data("./data/data.txt")

	res := find_squares(data)
	fmt.printf("Found %d squares\n", res)
}

read_data :: proc(filename: string) -> Map {
	file, err := os.open(filename)
	m := Map{}
	if err != nil {
		fmt.eprintf("error opening file %s: %v\n", filename, err)
		return m
	}
	defer os.close(file)

	reader: bufio.Reader
	bufio.reader_init(&reader, os.to_stream(file))
	defer bufio.reader_destroy(&reader)

	cnt := 0
	height := 0
	for {
		char: rune
		char, _, err = bufio.reader_read_rune(&reader)
		if err != nil {
			if err != .EOF {
				fmt.eprintf("Error reading file: %v\n", err)
			}
			break
		}

		if char == '\n' {
			height += 1
			if m.Width == 0 {
				m.Width = cnt
			}
		} else {
			append(&m.Data, char)
			cnt += 1
		}
	}
	m.Height = height + 1
	defer delete(m.Data)
	return m
}

find_squares :: proc(m: Map) -> int {
	total := 0
	for row := 0; row < m.Height; row += 1 {
		for col := 0; col < m.Width; col += 1 {
			val := get_coord_value(m, col, row)
			if val == '#' {
				// fmt.printf("Found # at %d,%d\n", col, row)
				tmpPoint := Point {
					Column = col,
					Row    = row,
				}
				for {
					next := find_next_in_row('#', tmpPoint, m)
					if next != {} {
						// get distance
						// fmt.printf("\t%v\n", next)
						distance := next.Column - col
						// fmt.printf("\tdistance: %d - %v, %v\n", distance, tmpPoint, next)
						c1Point := Point {
							Column = col,
							Row    = row + distance,
						}
						check1 := get_coord_value(m, c1Point.Column, c1Point.Row)
						c2Point := Point {
							Column = next.Column,
							Row    = next.Row + distance,
						}
						check2 := get_coord_value(m, c2Point.Column, c2Point.Row)
						// fmt.printf("\tD: %v = %r,  %v = %r\n", c1Point, check1, c2Point, check2)
						if check1 == '#' && check2 == '#' {
							total += 1
						}

						tmpPoint = next
					} else {
						break
					}
				}
			}
		}
	}
	return total
}

get_coord_value :: proc(m: Map, column: int, row: int) -> rune {
	index := (row * m.Width) + column
	if index > len(m.Data) - 1 {
		return {}
	}
	return m.Data[index]
}


find_next_in_row :: proc(char: rune, point: Point, m: Map) -> Point {
	for i := point.Column + 1; i < m.Width; i += 1 {
		val := get_coord_value(m, i, point.Row)
		if val == char {
			return Point{Column = i, Row = point.Row}
		}
	}
	return {}
}

@(test)
find_squares_test :: proc(t: ^testing.T) {
	t1Data := read_data("./data/test.txt")
	t1Res := find_squares(t1Data)
	testing.expect_value(t, t1Res, 1)

	t2Data := read_data("./data/test2.txt")
	t2Res := find_squares(t2Data)
	testing.expect_value(t, t2Res, 2)

	t3Data := read_data("./data/test3.txt")
	t3Res := find_squares(t3Data)
	testing.expect_value(t, t3Res, 5)

	t4Data := read_data("./data/test4.txt")
	t4Res := find_squares(t4Data)
	testing.expect_value(t, t4Res, 30)
}
