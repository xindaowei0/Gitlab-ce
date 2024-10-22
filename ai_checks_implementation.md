# AI Checks Implementation

This merge request implements the AI checks feature as described in issue [#500296](https://gitlab.com/gitlab-org/gitlab/-/issues/500296).

## Changes Made

1. Added a new route `/ai_checks` in `config/routes.rb`:
   ```ruby
   get '/ai_checks' => 'ai_checks#index'
   ```

2. Created a new controller `AiChecksController` in `app/controllers/ai_checks_controller.rb`:
   - Implemented the `index` action to check if AI is enabled for a given group
   - Added authorization checks to ensure only authorized users can access the AI status

3. Created a new view template `index.html.erb` in `app/views/ai_checks/index.html.erb`:
   - Displays whether AI is enabled or not for the group

## Implementation Details

- The `AiChecksController` checks if AI is enabled based on the group's subscription tier (Premium or Ultimate).
- Authorization is performed to ensure that only users with proper permissions can access the AI status.
- The controller responds to both HTML and JSON formats, allowing for flexible integration with frontend applications.

## Usage

To check if AI is enabled for a group, make a GET request to:

```
/-/ai_checks?group_path=your_group_path
```

The response will be either an HTML page or a JSON object (based on the requested format) indicating whether AI is enabled for the specified group.

## Testing

To test this feature:

1. Ensure you have groups with different subscription tiers (Free, Premium, Ultimate).
2. Make requests to the `/ai_checks` endpoint with different group paths.
3. Verify that the AI status is correctly reported based on the group's subscription tier.
4. Test with users who have different permission levels to ensure proper authorization.

## Next Steps

- Add more comprehensive tests for the new controller and its actions.
- Consider adding more detailed information about AI features available for each tier.
- Integrate this endpoint with frontend applications that need to check AI availability.

Please review the implementation and provide any feedback or suggestions for improvement.