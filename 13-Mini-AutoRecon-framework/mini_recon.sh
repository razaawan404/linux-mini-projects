#!/usr/bin/env bash

#PATH="/home/knight/Projects/linux-labs/mini_projects"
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

			scrp=$(find /home/knight/Projects/linux-labs/mini_projects -name "$mod")
			path_name=$(find /home/knight/Projects/linux-labs/mini_projects -name "path_names.txt" -print -quit)

			trim_filename="${mod%.sh}"
                        out_file="$PWD/${trim_filename}.txt"

                        > "$out_file"

			start=$(date +%s%N)

			echo "[MODULE] $mod"
			echo "[*] Running..."

			(
				cd "$(dirname "$path_name")" || exit 1
				$scrp -u "$target" >> "$out_file"

			)
                   	end=$(date +%s%N)

			elapsed=$((end - start))

			in_sec=$(awk "BEGIN {printf \"%.2f\", $elapsed / 1000000000}")

			printf "[+] Completed in %ss → %s\n" "$in_sec" "$trim_filename.txt"

			printf "\n\n"
		  ;;

		  log_parser.sh)

			scrp=$(find /home/knight/Projects/linux-labs/mini_projects -name "$mod")
			file=$(find /home/knight/Projects/linux-labs/mini_projects -name "access.log" -print -quit)


			trim_filename="${mod%.sh}"
			out_file="$PWD/${trim_filename}.txt"

			> "$out_file"
			start=$(date +%s%N)

			echo "[MODULE] $mod"
                        echo "[*] Running..."

			(
				cd "$(dirname "$file")" || exit 1
				$scrp -f "$file" -t "apache"  >> "$out_file"
			)
			end=$(date +%s%N)

                        elapsed=$((end - start))

                        in_sec=$(awk "BEGIN {printf \"%.2f\", $elapsed / 1000000000}")

                        printf "[+] Completed in %ss → %s\n" "$in_sec" "$trim_filename.txt"

			printf "\n\n"
		;;

		mini_whatweb.sh)

			scrp=$(find /home/knight/Projects/linux-labs/mini_projects -name "$mod")

			trim_filename="${mod%.sh}.txt"

			> "$trim_filename"

			start=$(date +%s%N)


			echo "[MODULE] $mod"
                        echo "[*] Running..."

			$scrp -u "$target" >> "$trim_filename"

			end=$(date +%s%N)

			elapsed=$(( end - start ))

			in_sec=$(awk "BEGIN {printf \"%.2f\", $elapsed / 1000000000}")

                        printf "[+] Completed in %ss → %s\n" "$in_sec" "$trim_filename"

                        printf "\n\n"
		;;

		mini_Gobuster.sh)

		       scrp=$(find /home/knight/Projects/linux-labs/mini_projects -name "$mod")
		       file=$(find /home/knight/Projects/linux-labs/mini_projects -name "small.txt" -print -quit)

		       trim_filename="${mod%.sh}"
		       out_file="$PWD/${trim_filename}.txt"

 		       > "$out_file"

		       echo "[MODULE] $mod"
                       echo "[*] Running..."

		       start=$(date +%s%N)

		      (

			#cd "$(dirname "$file")" || exit 1
			$scrp -u "$target" -w "$file" >> "$out_file"

		      )

		      end=$(date +%s%N)

		      elapsed=$(( end - start ))

		      in_sec=$(awk "BEGIN {printf \"%.2f\", $elapsed / 1000000000}")

                      printf "[+] Completed in %ss → %s\n" "$in_sec" "$trim_filename"

                      printf "\n\n"
		;;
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
