#!/usr/bin/env bash
set -eh
declare -a names
declare -a files

hlep() {
	echo "Usage: $0 [opts...] [disc names...]"
	echo "	Options:"
	echo "	--help    this help message"
	echo "	--dryrun  don't actually do anything; just print out the steps"
	echo "	--noeject don't automatically eject disc tray, implies --noclose"
	echo "	--noclose don't automatically close disc tray"
	echo "	-f <file> read names from <file>; one per line"
	echo "	-b <size>"
	echo "	--blocksize <size> block size to read/write, ie. 4M; refer to dd"
	exit
}

function opt() {
	case "$1" in
		"--help" | "-h")
			hlep;;

		"--noeject")
			NEJ=true;&

		"--noclose")
			NEC=true;;

		"--dryrun")
			DRY=true;;

		"-f")
			files+=("$2");;

		"-b" | "--blocksize")
			BS="$2";;
	esac
}

while [[ "${#@}" > 0 ]]; do
	if [[ "$1" =~ ^- && -n "$2" && "$2" =~ ^[^-] ]]; then
		opt "$1" "$2"
		shift
	elif [[ "$1" =~ ^- ]]; then
		opt "$1"
	else
		names+=("$1")
	fi
	shift
done

for f in ${files[@]}; do
	mapfile -t < "$f"
	for i in ${!MAPFILE[@]}; do
		names+=("${MAPFILE[$i]}")
	done
done

EJECT() {
	if [[ $DRY ]]; then
		echo "(eject)"
	elif [[ ! $NEJ ]]; then
		eject
	fi
}

EJECTC() {
	if [[ $DRY ]]; then
		echo "(close)"
	elif [[ ! ( $NEJ || $NEC ) ]]; then
		eject -t
	fi
}

READ() {
	local p="Close> (press enter)"
	if [[ $DRY ]]; then
		echo "$p"
	else
		read -p "$p"
	fi
}

DD() {
	if [[ $DRY ]]; then
		echo dd if="$1" of="$2" bs=4M status=progress
	else
		for((i=0; i<5; i++)); do
			sleep 5
			if dd if="$1" of="$2" bs="$BS" status=progress; then
				break
			fi
		done
	fi
}

EJECT
for i in ${!names[@]}; do
	image="${names[$i]}"
	if [[ "$image" =~ ^# ]]; then
		continue
	fi
	echo Insert disc for "$image"
	READ
	EJECTC
	DD /dev/sr0 "$image.iso"
	EJECT
done

