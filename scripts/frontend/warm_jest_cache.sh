#!/usr/bin/env bash

set -e

MAX_PER_TEST_FILE=50
TEST_DIR=spec/frontend/_warm_cache
TEST_FILE=""

# Define variables for paths to exclude
exclude_paths=(
    # Try to avoid side effects and unparseable files (e.g., node modules
    # we don't transpile for Jest, like mermaid) by excluding files we
    # normally wouldn't write specs for.
    # 
    # The most correct way to do this would be to parse all our spec files
    # and import all files *they* import, but that's a lot more effort.
    "app/assets/javascripts/main*.js"
    "*/app/assets/javascripts/main*.js"
    "app/assets/javascripts/behaviors/*"
    "*/app/assets/javascripts/behaviors/*"
    "app/assets/javascripts/entrypoints/*"
    "*/app/assets/javascripts/entrypoints/*"
    # This file imports the `mermaid` node module, which is written in ES
    # module format, and Jest isn't configured to transpile it. It's
    # surprising that we don't have any specs that even transitively
    # import mermaid.
    "app/assets/javascripts/lib/mermaid.js"
    # These *should* be in /pages/ 🤷
    "app/assets/javascripts/snippet/snippet_show.js"
    "app/assets/javascripts/admin/application_settings/setup_metrics_and_profiling.js"
    # Dev module
    "app/assets/javascripts/webpack_non_compiled_placeholder.js"
    # Rest
    "*/pages/*"
    "*.stories.js"
    "*/locale/*"
    # Thse ones have a problem with jQuery.ajaxPrefilter not being defined
    "app/assets/javascripts/lib/utils/rails_ujs.js"
    "app/assets/javascripts/profile/profile.js"
    "app/assets/javascripts/namespaces/leave_by_url.js"
    # These ones aren't working for some reason or another
    "app/assets/javascripts/blob/stl_viewer.js"
    "app/assets/javascripts/blob/3d_viewer/index.js"
    "app/assets/javascripts/filtered_search/dropdown_ajax_filter.js"

)

# Define variables for file extensions to include
include_extensions=(
    "*.js"
    "*.vue"
    "*.graphql"
)


rm -rf $TEST_DIR
mkdir -p $TEST_DIR

test_file_counter=0
import_counter=0;

run_find() {
  # Build the exclude options
  local exclude_options=""
  for path in "${exclude_paths[@]}"; do
      exclude_options+=" -not -path $path"
  done

  # Build the include options
  local include_options=""
  for extension in "${include_extensions[@]}"; do
      include_options+=" -name $extension -o"
  done
  include_options=${include_options% -o}  # Remove the last -o

  set -f
  find {ee/,}app/assets/javascripts -type f $exclude_options \( $include_options \)
  set +f
}

create_temp_file() {
  let "test_file_counter=test_file_counter+1"
  TEST_FILE="${TEST_DIR}/${test_file_counter}_spec.js"
  touch "$TEST_FILE"
}

close_temp_file() {
  echo "Closing file $TEST_FILE..."
  echo "" >> "$TEST_FILE"
  echo "it('nothing', () => { expect(1).toBe(1); })" >> "$TEST_FILE"
}

create_temp_file

# Loop through each file found by find
while IFS= read -r file; do
    echo "Writing file ${file}...."
    let "import_counter=import_counter+1"

    if ((import_counter == $MAX_PER_TEST_FILE)); then
      close_temp_file
      create_temp_file
      import_counter=0
    fi

    transformed_path=$(echo $file | sed -e 's/^app\/assets\/javascripts/\~/' | sed -e 's/^ee\/app\/assets\/javascripts/ee/' | sed -e 's/\.js$//')

    # Append something to the TEST_FILE
    echo "import '${transformed_path}';" >> "$TEST_FILE"
done < <(run_find)

close_temp_file

yarn run jest $TEST_DIR

rm -rf $TEST_DIR
