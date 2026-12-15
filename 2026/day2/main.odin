package main

import "core:fmt"
import "core:os"
import "core:strings"

Robot :: struct {
	waypoints:         string,
	curr_waypoint:     int,
	distance_traveled: int,
}

advance_robot_one :: proc(robot: ^Robot, destination: u8) {
	if !strings.contains_rune(robot.waypoints, rune(destination)) {
		return
	}


	distance: int

	for i in robot.curr_waypoint + 1 ..< len(robot.waypoints) {
		distance += 1
		if (robot.waypoints[i] == destination) {
			robot.curr_waypoint = i
			robot.distance_traveled += distance
			return
		}
	}

	for i in 0 ..= robot.curr_waypoint {
		distance += 1
		if (robot.waypoints[i] == destination) {
			robot.curr_waypoint = i
			robot.distance_traveled += distance
			return
		}
	}
}

advance_robot :: proc(robot: ^Robot, instructions: string) {
	for instruction in instructions {
		advance_robot_one(robot, u8(instruction))
	}
	print_robot(robot^)
}

print_robot :: proc(robot: Robot) {
	fmt.printf("curr waypoint : %c\n", robot.waypoints[robot.curr_waypoint])
	fmt.printf("robot distance traveled : %d\n", robot.distance_traveled)
}

find_farthest_char :: proc(c: u8) -> u8 {
	switch c {
	case 'r':
		return 'v'
	case 'o':
		return 'r'
	case 'y':
		return 'o'
	case 'g':
		return 'y'
	case 'b':
		return 'g'
	case 'v':
		return 'b'
	}
	return c
}

input_map_empty :: proc(input_map: map[rune]int) -> bool {
	empty := true
	for key, value in input_map {
		if value > 0 {
			empty = false
		}
	}
	return empty
}

rearrange_input :: proc(input: string) -> string {
	res := strings.builder_make()
	input_map := make(map[rune]int)
	defer delete(input_map)

	for instruction in input {
		switch instruction {
		case 'r', 'o', 'y', 'g', 'b', 'v':
			input_map[instruction] += 1
		}
	}
	strings.write_byte(&res, 'r')
	for !input_map_empty(input_map) {
		c := res.buf[len(res.buf) - 1]
		for (input_map[rune(c)] == 0) {
			c = find_farthest_char(c)
		}
		input_map[rune(c)] -= 1
		strings.write_byte(&res, c)
	}
	ordered_remove(&res.buf, 0)
	return strings.to_string(res)
}

main :: proc() {
	filepath := "input.txt"

	data, err := os.read_entire_file(filepath, context.allocator)
	if err != nil {
		fmt.eprintln("Failed to read file:", err)
		return
	}
	defer delete(data)

	input := strings.trim_space(string(data))
	robot: Robot
	robot.waypoints = "roygbv"
	fmt.printf("reaarange string : %s\n", rearrange_input(input))
	advance_robot(&robot, rearrange_input(input))
}
