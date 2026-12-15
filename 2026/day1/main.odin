package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

main :: proc() {
	filepath := "input.txt"

	data, err := os.read_entire_file(filepath, context.allocator)
	if err != nil {
		fmt.eprintln("Failed to read file:", err)
		return
	}
	defer delete(data)

	input := string(data)

	code := strings.builder_make()
	defer strings.builder_destroy(&code)

	scores := make(map[string]int)
	defer delete(scores)

	for token in strings.fields_iterator(&input) {
		if !(token in scores) {
			scores[strings.clone(token)] = 1
		} else {
			scores[token] += 1
		}
	}

	Entry :: struct {
		key: string,
		val: int,
	}
	bottom3: [3]Entry
	i: int
	for key, val in scores {
		if (i >= 3) {break}
		bottom3[i] = Entry {
			key = key,
			val = val,
		}
		i += 1
	}
	for key, val in scores {
		max_idx := 0
		for i in 1 ..< 3 {
			if bottom3[i].val > bottom3[max_idx].val {
				max_idx = i
			}
		}

		if val < bottom3[max_idx].val {
			bottom3[max_idx] = Entry {
				key = key,
				val = val,
			}
		}
	}

	res: int
	for item in bottom3 {
		fmt.printf("%s: %d\n", item.key, item.val)
		val, ok := strconv.parse_int(item.key)
		if !ok {
			fmt.println("Failed to parse string")
		}
		if (res > 0) {
			res *= val
		} else {
			res = val
		}
	}
	fmt.printf("FINAL RESULT : %d\n", res)
}
