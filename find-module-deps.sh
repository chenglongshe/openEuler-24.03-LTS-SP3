#!/bin/bash
set -eo pipefail

kernelver="$1"
rootdir="$2"
shift 2
user_modules=("$@")

depmod -b "${rootdir}" "${kernelver}"

modules_dep="${rootdir}/lib/modules/${kernelver}/modules.dep"
[[ -f "${modules_dep}" ]] || { echo "Error: ${modules_dep} not found" >&2; exit 1; }

all_deps=()

for module_rel in "${user_modules[@]}"; do
  module_line=$(grep -m1 -P "^(\\./)?${module_rel}\.ko\.xz:" "${modules_dep}" || true)
  
  if [[ -z "${module_line}" ]]; then
    echo "Warning: Module ${module_rel}.ko.xz not found" >&2
    continue
  fi

  deps_string="${module_line#*:}"
  read -ra deps <<< "${deps_string}"

  for dep in "${deps[@]}"; do
    dep_clean="${dep%.ko.xz}"
    all_deps+=("${dep_clean}")
  done
done

if [[ ${#all_deps[@]} -gt 0 ]]; then
  printf "%s\n" "${all_deps[@]}" | sort -u
else
  echo "Note: No dependencies found" >&2
fi
