import Search from './search';

document.addEventListener('DOMContentLoaded', () => {
  new Search(); // eslint-disable-line no-new
  const searchInput = document.getElementById('dashboard_search');
  const searchButton = document.getElementById('dashboard_search_button')
  const searchErrorField = document.getElementById('dashboard_search_error')
  const minValue = parseInt(searchInput.dataset.minLength, 10)


  function enableSearch() {
    searchButton.removeAttribute('disabled');
    searchInput.classList.remove("gl-field-error-outline")
    searchErrorField.classList.add('hidden')
  }

  function disableSearch() {
    searchButton.setAttribute('disabled', true);
    searchInput.classList.add("gl-field-error-outline")
    searchErrorField.innerHTML = searchInput.dataset.lengthErrorMessage
    searchErrorField.classList.remove('hidden')
  }

  searchInput.addEventListener('input', () => {
    if (searchInput.value.length >= minValue) {
      enableSearch();
    } else{
      disableSearch();
    }
  });
});

