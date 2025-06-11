import Vue from 'vue';
import AgenticAiApp from './agentic_ai_app.vue';

console.log('Agentic AI module loaded!');

document.addEventListener('DOMContentLoaded', function() {
  console.log('Agentic AI DOMContentLoaded');
  
  // Initialize Vue component
  const agenticAiElement = document.querySelector('agentic-ai-app');
  if (agenticAiElement) {
    console.log('Found agentic-ai-app element, mounting Vue component');
    
    new Vue({
      el: agenticAiElement,
      render: (h) => h(AgenticAiApp, {
        props: {
          currentProject: agenticAiElement.getAttribute(':current-project') ? JSON.parse(agenticAiElement.getAttribute(':current-project')) : null,
          currentUser: agenticAiElement.getAttribute(':current-user') ? JSON.parse(agenticAiElement.getAttribute(':current-user')) : null,
          currentPageContext: agenticAiElement.getAttribute(':current-page-context') ? JSON.parse(agenticAiElement.getAttribute(':current-page-context')) : {}
        }
      })
    });
  }
  
  // Panel toggle functionality
  const button = document.querySelector('.agentic-panel-trigger');
  console.log('Found button:', button);
  
  if (button) {
    button.addEventListener('click', function(e) {
      e.preventDefault();
      console.log('Button clicked!');
      toggleAgenticPanel();
    });
  }
});

function toggleAgenticPanel() {
  const panel = document.getElementById('agentic-ai-panel');
  const body = document.body;
  
  console.log('Panel:', panel);
  
  if (panel && panel.classList.contains('is-open')) {
    panel.classList.remove('is-open');
    body.classList.remove('agentic-panel-open');
    console.log('Panel closed');
  } else if (panel) {
    panel.classList.add('is-open');
    body.classList.add('agentic-panel-open');
    console.log('Panel opened');
  }
}