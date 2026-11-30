document.addEventListener('DOMContentLoaded', () => {
  const message = document.getElementById('message');
  const button = document.getElementById('btn');
  let clicks = 0;

  message.textContent = 'Page loaded at ' + new Date().toLocaleTimeString();

  button.addEventListener('click', () => {
    clicks += 1;
    message.textContent = `Button clicked ${clicks} time(s)`;
  });
});
