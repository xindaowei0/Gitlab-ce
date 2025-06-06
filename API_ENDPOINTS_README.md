# GitLab API Endpoints Extractor

This tool helps you extract all endpoints from the GitLab API using the Grape framework. It provides HTTP method, path, and attributes for each endpoint.

## Features

- Extract all Grape API endpoints from GitLab
- Get HTTP method, path, and parameters for each endpoint
- Output in various formats (text, JSON, CSV)
- Includes feature categories and descriptions

## Usage Options

### Option 1: Using the Rake Tasks

We've added rake tasks to extract API endpoints. From your GitLab installation directory:

```bash
# Display all endpoints in terminal
bundle exec rake gitlab:api:extract_endpoints

# Save endpoints to a JSON file (default: api_endpoints.json)
bundle exec rake gitlab:api:save_endpoints_to_json

# Save endpoints to a CSV file (default: api_endpoints.csv)
bundle exec rake gitlab:api:save_endpoints_to_csv

# Specify a custom output file
OUTPUT_FILE=my_endpoints.json bundle exec rake gitlab:api:save_endpoints_to_json
```

### Option 2: Using the Standalone Script

For a more flexible approach, use the standalone script:

```bash
# Display all endpoints in terminal
bundle exec ruby fetch_grape_endpoints.rb

# Output as JSON
bundle exec ruby fetch_grape_endpoints.rb --format=json > api_endpoints.json

# Output as CSV
bundle exec ruby fetch_grape_endpoints.rb --format=csv > api_endpoints.csv
```

## Understanding the Output

Each endpoint includes:

- **method**: The HTTP method (GET, POST, PUT, DELETE, etc.)
- **path**: The full API path
- **params**: Parameter details (name, type, required status, description)
- **description**: The endpoint description (if available)
- **feature_category**: The GitLab feature category for the endpoint

## Example Output

### Text Format
```
GET     /api/v4/projects/:id/repository/branches                                     id(String|Integer,required) - The ID or URL-encoded path of the project
POST    /api/v4/projects/:id/repository/branches                                     id(String|Integer,required) - The ID or URL-encoded path of the project, branch(String,required) - The name of the branch, ref(String,required) - Create branch from commit sha or existing branch
```

### JSON Format
```json
[
  {
    "method": "GET",
    "path": "/api/v4/projects/:id/repository/branches",
    "params": {
      "id": {
        "desc": "The ID or URL-encoded path of the project",
        "required": true,
        "types": ["String", "Integer"]
      }
    },
    "description": "Get a project repository branches",
    "feature_category": "source_code_management"
  }
]
```

## Implementation Details

The extractor uses GitLab's `Gitlab::RequestEndpoints` to access all defined Grape routes. It then processes each route to extract relevant information including HTTP method, path, parameters, descriptions, and feature categories.

Key files:
- `lib/gitlab/api_endpoints_extractor.rb`: Core logic for extracting endpoint details
- `lib/tasks/gitlab/api_endpoints.rake`: Rake tasks for easy command-line usage
- `fetch_grape_endpoints.rb`: Standalone script with formatting options