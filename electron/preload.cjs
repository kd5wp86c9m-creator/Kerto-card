// Deliberately minimal preload: renderer remains isolated from Node.js APIs.
window.addEventListener('DOMContentLoaded', () => {
  document.documentElement.dataset.kertoDesktop = 'true';
});
