#!/usr/bin/env bash


while getopts ":t:o:" opts; do

	case "$opts" in

		t) target="$OPTARG" ;;
		o) output="$OPTARG" ;;

	esac
done

validate_args "$target" "$output"
