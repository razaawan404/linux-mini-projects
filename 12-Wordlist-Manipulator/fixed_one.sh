#!/usr/bin/env bash

OUTPUT_STATUS=0

validate_file() {
	local file="$1"

	if [[ -z "$file" ]]; then
		echo "./word_manipulator.sh: option requires an argument -- f"
		return 1
	elif [[ ! -f "$file" ]]; then
		echo "Error! File not exist"
		return 1
	fi

	echo "$file"
}

validate_proc() {
	local raw_proc=("$@")
	local expanded_proc=()

	if [[ ${#raw_proc[@]} -eq 0 || -z "${raw_proc[0]}" ]]; then
		echo "./word_manipulator.sh: option requires an argument -- p"
		return 1
	fi

	for raw_item in "${raw_proc[@]}"; do
		IFS=',' read -ra split_items <<< "$raw_item"
		for item in "${split_items[@]}"; do
			if [[ -z "$item" ]]; then
				echo "Error: empty operation in -p"
				return 1
			fi
			expanded_proc+=("$item")
		done
	done

	for item in "${expanded_proc[@]}"; do
		case "$item" in
			upper|lower|cap|reverse|leet|dedupe) ;;
			prepend:*|append:*)
				if [[ -z "${item#*:}" ]]; then
					echo "Error: empty value for ${item%%:*}"
					return 1
				fi
				;;
			length:*:*)
				local temp="${item#length:}"
				local min="${temp%%:*}"
				local max="${temp##*:}"
				if ! [[ "$min" =~ ^[0-9]+$ && "$max" =~ ^[0-9]+$ ]] || (( min > max )); then
					echo "Error: invalid length range '$item' (expected length:min:max with min <= max)"
					return 1
				fi
				;;
			*)
				echo "Error: unknown operation proc: $item"
				return 1
				;;
		esac
	done

	local ops_str
	printf -v ops_str "%s," "${expanded_proc[@]}"
	echo "${ops_str%,}"
}

validate_output() {
	local output="$1"

	if [[ -z "$output" ]]; then
		echo "./word_manipulator.sh: option requires an argument -- o"
		return 1
	fi

	echo "$output"
}

main() {
	local file="$1"
	local output="$2"
	shift 2
	local proc=("$@")

	local v_file v_proc v_o

	if ! v_file=$(validate_file "$file"); then
		echo "$v_file"
		return 1
	fi

	if ! v_proc=$(validate_proc "${proc[@]}"); then
		echo "$v_proc"
		return 1
	fi

	if v_o=$(validate_output "$output"); then
		OUTPUT_STATUS=1
	else
		OUTPUT_STATUS=0
		echo "$v_o"
		return 1
	fi

	if [[ "$OUTPUT_STATUS" -eq 1 ]]; then
		run "$v_file" "$v_proc" "$v_o"
	else
		run "$v_file" "$v_proc" "No Output"
	fi
}

run() {
	local file="$1"
	local proc_str="$2"
	local output="$3"

	# Split the validated comma-separated string back into an array
	local proc=()
	IFS=',' read -ra proc <<< "$proc_str"

	local count _date
	count=$(wc -l < "$file")
	_date=$(date +"%Y-%m-%d %H-%M")

	printf "\n=================================\n"
	printf "%5s %-10s\n" " " "Wordlist Manipulator"
	printf "%5s %-10s : %s\n" " " "File" "$file"
	printf "%5s %-10s : %s\n" " " "Output" "$output"
	printf "%5s %-10s : %s\n" " " "Ops" "${proc[*]}"
	printf "%5s %-10s : %s\n" " " "Words" "$count"
	printf "%5s %-10s : %s\n" " " "Date" "$_date"
	printf "=================================\n"

	printf "\n"
	printf "[*] %s...\n" "Applying Operation"

	operations "$file" "$output" "${proc[@]}"
}

operations() {
	local file="$1"
	local output="$2"
	shift 2
	local ops=("$@")

	echo -e "\n"
	echo "Operations: ${ops[*]}"

	for item in "${ops[@]}"; do
		case "$item" in
			upper)
				shuf -n 10 "$file" | awk '{print toupper($0)}' >> "$output"
				printf "%-20s : done → 10 words\n" "[+] upper"
				;;

			lower)
				shuf -n 10 "$file" | awk '{print tolower($0)}' >> "$output"
				printf "%-20s : done → 10 words\n" "[+] lower"
				;;

			reverse)
				shuf -n 10 "$file" | rev >> "$output"
				printf "%-20s : done → 10 words\n" "[+] reverse"
				;;

			prepend:*)
				local prefix="${item#prepend:}"
				while IFS= read -r line; do
					echo "${prefix}${line}" >> "$output"
				done < <(shuf -n 10 "$file")
				printf "%-20s : done → 10 words\n" "[+] prepend"
				;;

			append:*)
				local postfix="${item#append:}"
				while IFS= read -r line; do
					echo "${line}${postfix}" >> "$output"
				done < <(shuf -n 10 "$file")
				printf "%-20s : done → 10 words\n" "[+] append"
				;;

			dedupe)
				local removed
				if [[ -s "$output" ]]; then
					rm -f "out.tmp"
					removed=$(awk '
						!seen[$0]++ { print > "out.tmp" ; next }
						{ dupes++ }
						END { print dupes + 0 }
					' "$output")
					if [[ -f "out.tmp" ]]; then
						mv "out.tmp" "$output"
						printf "%-20s : done → removed %d words\n" "[+] dedupe" "$removed"
					fi
				else
					printf "%-20s : skipped (output file is empty)\n" "[!] dedupe"
				fi
				;;

			length:*:*)
				local temp="${item#length:}"
				local min="${temp%%:*}"
				local max="${temp##*:}"

				if [[ -s "$output" ]]; then
					rm -f "out.tmp"
					local removed
					removed=$(awk -v min="$min" -v max="$max" '
						length >= min && length <= max { print > "out.tmp"; next }
						{ count++ }
						END { print count + 0 }
					' "$output")

					if [[ -f "out.tmp" ]]; then
						mv "out.tmp" "$output"
						printf "%-20s : done → removed %d words outside range\n" "[+] length" "$removed"
					else
						printf "%-20s : skipped (no words matched range)\n" "[!] length"
					fi
				else
					printf "%-20s : skipped (output file is empty)\n" "[!] length"
				fi
				;;

			cap)
				;;
		esac
	done
}

file=""
output=""
proc=()

while getopts ":f:p:o:" opts; do
	case "$opts" in
		f) file="$OPTARG" ;;
		p) proc+=("$OPTARG") ;;
		o) output="$OPTARG" ;;
		:)
			echo "./word_manipulator.sh: option requires an argument -- $OPTARG" >&2
			exit 1
			;;
		\?)
			echo "./word_manipulator.sh: illegal option -- $OPTARG" >&2
			exit 1
			;;
	esac
done

main "$file" "$output" "${proc[@]}"
