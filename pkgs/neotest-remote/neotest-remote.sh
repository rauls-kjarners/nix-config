# shellcheck shell=bash
# Runs PHPUnit/Paratest inside the docker-compose "app" service for neotest,
# mapping host paths to container paths like PhpStorm's remote interpreter.

container_name="app"
junit_local_path=".neotest-junit.xml"
junit_host_path=""
args=()

while [[ $# -gt 0 ]]; do
  arg="$1"
  if [[ "$arg" == "--log-junit" ]]; then
    shift
    junit_host_path="$1"
    args+=("--log-junit" "$junit_local_path")
  elif [[ "$arg" == --log-junit=* ]]; then
    junit_host_path="${arg#--log-junit=}"
    args+=("--log-junit=$junit_local_path")
  elif [[ "$arg" == "$PWD" ]]; then
    # Drop the project root so paratest uses phpunit.xml.dist instead of scanning vendor/.
    :
  elif [[ "$arg" == "$PWD/"* ]]; then
    args+=("${arg#"$PWD/"}")
  else
    args+=("$arg")
  fi
  shift
done

if [[ -f vendor/bin/paratest ]]; then
  cmd=vendor/bin/paratest
  args=("--processes=${PARATEST_PROCESSES:-6}" "${args[@]}")
else
  cmd=vendor/bin/phpunit
fi

exit_code=0
docker-compose run --rm -T --no-deps "$container_name" "$cmd" "${args[@]}" || exit_code=$?

if [[ -n "$junit_host_path" && -f "$junit_local_path" ]]; then
  # Neotest matches results by host path.
  sed -i "s|file=\"/app/|file=\"$PWD/|g" "$junit_local_path"
  mkdir -p "$(dirname "$junit_host_path")"
  mv "$junit_local_path" "$junit_host_path"
fi

exit "$exit_code"
