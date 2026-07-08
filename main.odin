package main

import "core:fmt"
import "core:os"

table_map: [9][9]int
temp_map: [9][9]int

main :: proc() {
	file_path: string = "/home/mouton/Project/SudokuResolver_Odin/grid.txt"
	init_map()
	load_file(file_path)
	temp_map = table_map
	if brute_force_solve() {
		fmt.println("Sudoku solved")
		fmt.println(table_map)
	} else {
		fmt.println("Can not solve it")
	}
}

load_file :: proc(file_path: string) {
	data, error := os.read_entire_file_from_path(file_path, context.allocator)
	if error != nil {
		fmt.println("Could not load the file")
		return
	}
	defer delete(data, context.allocator)

	file_content := string(data)
	row, col: int = 0, 0
	for char in file_content {
		if row >= 9 do break

		switch char {
		case '\r', '_':
			continue
		case '\n':
			if col > 0 {
				row += 1
				col = 0
			}
		case '1' ..= '9':
			if col < 9 {
				table_map[row][col] = int(char - '0')
				col += 1
			}
		case ' ':
			col += 1
		}
	}
}

init_map :: proc() {
	for i := 0; i < 9; i += 1 {
		for j := 0; j < 9; j += 1 {
			table_map[i][j] = 0
		}
	}
}

is_valid :: proc(row, col, num: int) -> bool {
	for j := 0; j < 9; j += 1 {
		if table_map[row][j] == num do return false
	}

	for i := 0; i < 9; i += 1 {
		if table_map[i][col] == num do return false
	}
	box_row_start := row / 3
	box_col_start := col / 3
	for i := 0; i < 3; i += 1 {
		for j := 0; j < 3; j += 1 {
			if table_map[box_row_start + i][box_col_start + i] == num do return false
		}
	}
	return true
}

brute_force_solve :: proc() -> bool {
	row, col, found_empty := find_empty_cell()
	if !found_empty do return true
	for num := 1; num <= 9; num += 1 {
		if is_valid(row, col, num) {
			table_map[row][col] = num
			if brute_force_solve() do return true
			table_map[row][col] = 0
		}
	}
	return false
}

find_empty_cell :: proc() -> (row: int, col: int, found: bool) {
	for i := 0; i < 9; i += 1 {
		for j := 0; j < 9; j += 1 {
			if table_map[i][j] == 0 do return i, j, true
		}
	}
	return -1, -1, false
}

/*
resolve_grid :: proc() {
	for i := 0; i < 9; i += 1 {
		all_num: [9]int

		for i := 1; i <= 9; i += 1 {
			all_num[i] = i
		}

		for j := 0; j < 9; j += 1 {
			if table_map[j][i] != 0 {
				for &num in all_num {
					if num == table_map[j][i] do num = 0
				}
			}
		}
		for j := 0; j < 9; j += 1 {
			if table_map[j][i] != 0 do continue
		}
	}
}

check_line :: proc(line: [9]int) -> (result: bool = true) {
	all_num: [9]int
	for i := 1; i <= 9; i += 1 {
		all_num[i] = i
	}

	for num_line in line {
		if num_line < 1 || num_line > 9 do return false

		for &num in all_num {
			if num == num_line || num == 0 {
				num = 0
			} else do return false
		}
	}
	return result
}
*/
