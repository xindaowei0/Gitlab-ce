// Catalog Servers JavaScript

document.addEventListener('DOMContentLoaded', function() {
  // This file contains server-side filtering logic for the catalog servers index page
  // For the client-side filtering on the new resource page, see catalog_servers/search.js
  
  const searchForm = document.querySelector('.js-search-form');
  const searchInput = document.querySelector('[data-testid="search-servers-input"]');
  const sortLinks = document.querySelectorAll('[data-sort]');
  const filterLinks = document.querySelectorAll('[data-filter]');
  
  if (!searchInput || !searchForm) return;
  
  // Function to update the form hidden fields and submit
  function updateFormAndSubmit(params = {}) {
    // Update hidden fields if needed
    if (params.sort) {
      const sortField = document.querySelector('input[name="sort"]');
      if (sortField) sortField.value = params.sort;
    }
    
    if (params.filter) {
      const filterField = document.querySelector('input[name="filter"]');
      if (filterField) filterField.value = params.filter;
    }
    
    // Submit the form
    searchForm.submit();
  }
  
  // Handle search input (with debounce)
  let searchTimeout;
  searchInput.addEventListener('input', function() {
    clearTimeout(searchTimeout);
    searchTimeout = setTimeout(() => {
      // Only submit if there's a value or if clearing a previous search
      if (this.value.trim() !== '' || (this.value.trim() === '' && new URLSearchParams(window.location.search).has('search'))) {
        searchForm.submit();
      }
    }, 500); // 500ms debounce
  });
  
  // Handle Enter key in search input
  searchInput.addEventListener('keypress', function(e) {
    if (e.key === 'Enter') {
      e.preventDefault();
      searchForm.submit();
    }
  });
  
  // Handle sort links
  sortLinks.forEach(link => {
    link.addEventListener('click', function(e) {
      e.preventDefault();
      const sortValue = this.dataset.sort;
      
      // Update the hidden sort field
      const sortField = document.querySelector('input[name="sort"]');
      if (sortField) sortField.value = sortValue;
      
      // Submit the form
      searchForm.submit();
    });
  });
  
  // Handle filter links
  filterLinks.forEach(link => {
    link.addEventListener('click', function(e) {
      e.preventDefault();
      const filterValue = this.dataset.filter;
      
      // Update the hidden filter field
      const filterField = document.querySelector('input[name="filter"]');
      if (filterField) filterField.value = filterValue;
      
      // Submit the form
      searchForm.submit();
    });
  });
});