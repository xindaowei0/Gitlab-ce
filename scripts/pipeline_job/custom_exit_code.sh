# in scripts/pipeline_job/custom_exit_code.sh, write a function that would check the previous command's exit code, if it was not 0, use the gitlab api documented in https://docs.gitlab.com/ee/api/jobs.html#get-a-log-file  to check the job trace, and if the trace has the "fatal: remote error: GitLab is currently unable to handle this request due to load" substring, change the exit code to 113

source scripts/slack_notification/job_exit_code_notification.sh

function check_exit_code_and_trace() {
    # local exit_code=$1
  local exit_code=$?
    # echo $exit_code
  if [ $exit_code -ne 0 ]; then
    local job_id=$CI_JOB_ID
    local project_id=$CI_PROJECT_ID
    local trace_url="${CI_API_V4_URL}/projects/${project_id}/jobs/${job_id}/trace"

    # Get the job trace using GitLab API
    local trace
    trace=$(curl --silent --header "PRIVATE-TOKEN: ${CI_JOB_TOKEN}" "${trace_url}")

    # Check if the trace contains the specific error message
    if echo "$trace" | grep -q "fatal: remote error: GitLab is currently unable to handle this request due to load"; then
      echo "Detected GitLab overload error in job trace. Changing exit code to 113."

      alert_job_in_slack $new_exit_code "Job failed due to gitlab.com overload."
    # echo "exiting 113"
      exit 113
    else
      # If the error message is not found, exit with the original exit code
      exit $exit_code
    # echo "not changing exit code"
    fi
  fi
}
