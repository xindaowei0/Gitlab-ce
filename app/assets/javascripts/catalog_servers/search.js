document.addEventListener('DOMContentLoaded', () => {
  const searchInput = document.getElementById('catalog-server-search');
  if (!searchInput) return;

  const catalogServerCards = document.querySelectorAll('.catalog-server-card');
  const noResultsMessage = document.createElement('div');
  noResultsMessage.className = 'col-12 gl-text-center gl-py-5';
  noResultsMessage.innerHTML = '<p class="gl-text-secondary gl-font-italic">No catalog servers match your search criteria</p>';
  noResultsMessage.style.display = 'none';
  
  const catalogServersContainer = document.getElementById('catalog-servers-container');
  catalogServersContainer.appendChild(noResultsMessage);

  searchInput.addEventListener('input', (e) => {
    const searchTerm = e.target.value.trim().toLowerCase();
    let visibleCount = 0;

    catalogServerCards.forEach(card => {
      const name = card.dataset.name || '';
      const description = card.dataset.description || '';
      const repository = card.dataset.repository || '';
      
      const isMatch = name.includes(searchTerm) || 
                      description.includes(searchTerm) || 
                      repository.includes(searchTerm);
      
      card.style.display = isMatch ? 'block' : 'none';
      
      if (isMatch) {
        visibleCount++;
      }
    });

    noResultsMessage.style.display = visibleCount === 0 ? 'block' : 'none';
  });
});