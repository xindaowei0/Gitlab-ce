# Incidents UI Changes: Split "Sort and filter" button into separate controls

## Overview

This document describes the changes made to the Incidents page to split the single "Sort and filter" button into separate controls for activity filter and sort order, matching the UI pattern used in Issues and Epics pages.

## Problem Statement

The Incidents page had a single "Sort and filter" button, while Issues and Epics pages already had separate controls:
1. A button to toggle whether all activity should be shown
2. A button for sort order

This inconsistency in UI patterns across the product needed to be addressed for better user experience and consistency.

## Solution

### Before Changes
- Used `PaginatedTableWithSearchAndTabs` component
- Single "Sort and filter" button combining both filtering and sorting functionality
- Table-based layout with Bootstrap Vue components

### After Changes
- Uses `IssuableList` component (same as Issues and Epics)
- Separate buttons for activity filter and sort order
- Consistent UI pattern across Issues, Epics, and Incidents
- All existing functionality preserved

## Files Modified

### Core Component
- `app/assets/javascripts/incidents/components/incidents_list.vue`
  - Replaced `PaginatedTableWithSearchAndTabs` with `IssuableList`
  - Updated imports, data structure, computed properties, and methods
  - Maintained all existing functionality while adopting separate controls

### Tests
- `spec/frontend/incidents/components/incidents_list_spec.js`
  - Updated test structure to work with `IssuableList` component
  - Replaced table-specific tests with IssuableList prop and event tests
  - Added tests for separate controls functionality
  - Maintained test coverage for all existing features

### Backup
- `app/assets/javascripts/incidents/components/incidents_list.vue.backup`
  - Created backup of original implementation for reference

## Technical Changes

### Component Structure
```javascript
// Before
import PaginatedTableWithSearchAndTabs from '~/vue_shared/components/paginated_table_with_search_and_tabs/paginated_table_with_search_and_tabs.vue';

// After  
import IssuableList from '~/vue_shared/issuable/list/components/issuable_list_root.vue';
```

### Data Structure
```javascript
// Before
data() {
  return {
    sort: 'CREATED_DESC',
    sortDesc: true,
    statusFilter: '',
    filteredByStatus: '',
    searchTerm: this.textQuery,
    authorUsername: this.authorUsernameQuery,
    assigneeUsername: this.assigneeUsernameQuery,
    pagination: initialPaginationState,
  };
}

// After
data() {
  return {
    sortKey: 'CREATED_DESC',
    state: STATUS_OPEN,
    filterTokens: [],
    pageParams: {},
    pageSize: DEFAULT_PAGE_SIZE,
  };
}
```

### Event Handling
```javascript
// Before - Single component handling both sort and filter
@tabs-changed="statusChanged"
@filters-changed="filtersChanged"
@sort-changed="fetchSortedData"

// After - Separate event handlers for each control
@click-tab="handleClickTab"
@filter="handleFilter"  
@sort="handleSort"
```

## New Features

### Separate Controls
1. **Activity Filter Toggle**: Separate button to toggle between different activity states (Open, Closed, All)
2. **Sort Order Dropdown**: Dedicated dropdown for selecting sort criteria and direction

### Search Tokens
Added proper search token configuration for filtering by:
- Author
- Assignee

### Sort Options
Configured sort options for:
- Created date
- Severity
- Escalation status
- Time to SLA
- Published status

## Compatibility

### Preserved Functionality
- All existing incident management features work unchanged
- Create incident button functionality maintained
- Pagination and navigation preserved
- Error handling and loading states maintained
- Empty state handling preserved
- Tracking and analytics continue to work

### API Compatibility
- GraphQL queries remain the same
- Data fetching logic unchanged
- URL parameter handling maintained through IssuableList

## Testing

### Updated Test Coverage
- Component rendering tests updated for IssuableList
- Event handling tests for separate controls
- Props validation for new component structure
- Integration tests for filter and sort functionality
- Maintained all existing test scenarios

### Test Structure Changes
```javascript
// Before
const findTable = () => wrapper.findComponent(GlTable);
const findPaginatedTable = () => wrapper.findComponent(PaginatedTableWithSearchAndTabs);

// After
const findIssuableList = () => wrapper.findComponent(IssuableList);
```

## Migration Notes

### For Developers
1. The component interface remains the same - no changes needed in parent components
2. All injected dependencies remain unchanged
3. Event emissions and prop requirements are maintained
4. CSS classes and styling are handled by IssuableList component

### For Users
1. UI now matches Issues and Epics pages for consistency
2. Separate controls provide clearer functionality separation
3. All existing features and workflows remain unchanged
4. No learning curve required - familiar pattern from other pages

## Acceptance Criteria Verification

✅ The Incidents page has separate buttons for activity filter and sort order  
✅ The UI matches the pattern used in Issues and Epics  
✅ All functionality is preserved  
✅ No regression in existing features  
✅ Tests are updated and aligned with Issues and Epics  

## Future Considerations

### Potential Enhancements
1. Additional filter tokens could be added (labels, milestones, etc.)
2. Bulk edit functionality could be integrated
3. Advanced search capabilities could be expanded

### Maintenance
1. Changes to IssuableList component will automatically benefit Incidents
2. Consistent patterns make future UI updates easier
3. Shared component reduces maintenance overhead

## Rollback Plan

If issues arise, the original implementation can be restored from:
- `app/assets/javascripts/incidents/components/incidents_list.vue.backup`
- Git history contains all previous versions
- Tests can be reverted to previous structure

## Related Issues

- Original issue: #578585
- Related MR: !210368 (draft, had conflicts)

## Conclusion

The changes successfully implement separate controls for the Incidents page, bringing UI consistency across Issues, Epics, and Incidents while preserving all existing functionality and maintaining comprehensive test coverage.