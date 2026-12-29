#!/usr/bin/env bash


t_validation(){

	local t_url="$1"

	if [[ -z "$t_url" ]]; then

		echo "./mini_recon.sh: option requires an argument -- t"
		return 1
	fi

	if [[ ! "$t_url" =~ ^https?://[a-zA-Z0-9._-]+(:[0-9]+)?(/.*)?$ ]]; then

		echo "Invalid Url: Correct Format (http(s)//target.com)"
		return 1
	fi

	echo "$t_url"

}
o_validation(){

	local path="$1"
	local dte=$(date +"%Y-%m%-d")

	if [[ -z "$output" ]]; then

		echo "./mini_recon.sh: option requires an argument -- o"
		return 1
	fi

	if [[ -n "$path" ]]; then

		path="${path%/}/"
	fi

	echo "$path"
}
validate_args(){

	local target="$1"
	local output="$2"

	if ! v_t=$(t_validation "$target"); then

		echo "$v_t"
		return 1
	fi

	if ! v_o=$(o_validation "$output"); then

		echo "$v_o"
		return 1
	fi

	main "$v_t" "$v_o"

}
main(){

	local target="$1"
	local output="$2"

	local date_time=$(date +"%Y-%m-%d %H-%M")

	local dte=$(date +"%Y-%m-%d")

	local clean_url="${target%:*}"
	path="${output}${clean_url}_${dte}"

	printf "\n=========================================\n"
	printf "%5s %s\n" " " "Mini AutoRecon"
	printf "%5s %-10s : %s\n" " " "Target" "$target"
	printf "%5s %-10s : %s\n" " " "Output" "$path"
	printf "%5s %-10s : %s\n" " " "Date" "$date_time"
	printf "===========================================\n"


	find_modules "$target" "$output"
}
find_modules(){

	local target="$1"
	local output="$2"

	echo -e "\n[*] Loading modules..."

	count=$(find /home/knight/Projects/linux-labs/mini_projects -path "*/13-Mini-AutoRecon-framework" -prune \
		-o -type f -name "*.sh" -print | wc -l)

	echo -e "[+] Found $count modules\n\n"

	Running_Modules "$target" "$output"
}
Running_Modules(){

	local target="$1"
	local output="$2"

	mapfile -t path < <(find /home/knight/Projects/linux-labs/mini_projects -path "*/13-Mini-AutoRecon-framework" -prune \
                -o -type f -name "*.sh" -printf "%f\n")

	mapfile -t modules < <(find /home/knight/Projects/linux-labs/mini_projects -path "*/13-Mini-AutoRecon-framework" -prune \
                -o -type f -name "*.sh" -printf "%f\n")


	for mod in "${modules[@]}"; 
	do

		case "$mod" in

		   mini_nikato.sh)

			start=$(date +%s%N)
			scrp=$(find /home/knight/Projects/linux-labs/mini_projects -name "$mod")
			path_name=$(find /home/knight/Projects/linux-labs/mini_projects -name "path_names.txt" -print -quit)

			OUT_DIR="$PWD"

			echo "[MODULE] $mod"
			echo "[*] Running..."

			(
				> "$OUT_DIR/$mod.txt"
				cd "$(dirname "$path_name")" || exit 1
				$scrp -u "$target" >> "$OUT_DIR/$mod.txt"

			)
                   	end=$(date +%s%N)

			elapsed=$((end - start))

			in_sec=$(awk "BEGIN {printf \"%.2f\", $elapsed / 1000000000}")

			printf "[+] Completed in %ss → %s\n" "$in_sec" "$mod.txt"
		esac

	done

}
while getopts ":t:o:" opts; do

	case "$opts" in

		t) target="$OPTARG" ;;
		o) output="$OPTARG" ;;

	esac
done

validate_args "$target" "$output"
