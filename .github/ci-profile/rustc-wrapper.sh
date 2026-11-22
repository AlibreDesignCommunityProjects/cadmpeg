#!/usr/bin/env bash
set -u
compiler=$1; shift
args=("$@")
name= test_unit=0
for ((i=0; i<${#args[@]}; i++)); do
  if [[ ${args[i]} == --crate-name ]]; then name=${args[i+1]}; fi
  if [[ ${args[i]} == --test ]]; then test_unit=1; fi
done
if [[ $name != cadmpeg_ir && $name != cadmpeg_codec_f3d ]]; then exec "$compiler" "${args[@]}"; fi
unit=${name}-lib
if (( test_unit )); then unit=${name}-lib-test; fi
mkdir -p measurement
printf '%q ' "$compiler" "${args[@]}" > "measurement/${unit}.args"
printf '\n' >> "measurement/${unit}.args"
if [[ ${PROFILE_IR_TEST_ONLY:-0} == 1 && $unit != cadmpeg_ir-lib-test ]]; then exec "$compiler" "${args[@]}"; fi
if [[ $PROFILE_MODE == time ]]; then
  exec "$compiler" "${args[@]}" -Z time-passes 2> >(tee "measurement/${unit}.time" >&2)
fi
for ((i=0; i<${#args[@]}; i++)); do
  if [[ ${args[i]} == --emit=* ]]; then args[i]="${args[i]},llvm-ir"; fi
done
"$compiler" "${args[@]}"
status=$?
if [[ $unit == cadmpeg_ir-lib-test && $status == 0 ]]; then touch measurement/ir-test-complete; exit 42; fi
exit "$status"
