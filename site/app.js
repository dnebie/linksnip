
const form = document.getElementById("shorten-form");
const longUrlInput = document.getElementById("long-url");
const errorMsg = document.getElementById("error-msg");
const resultBox = document.getElementById("result-box");
const shortUrlLink = document.getElementById("short-url");
const copyBtn = document.getElementById("copy-btn");
const copyFeedback = document.getElementById("copy-feedback");

function generateShortCode(length = 6) {
  const chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
  let code = "";
  for (let i = 0; i < length; i++) {
    code += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return code;
}

form.addEventListener("submit", function (event) {
  event.preventDefault();
  errorMsg.classList.add("hidden");
  copyFeedback.textContent = "";

  const url = longUrlInput.value.trim();
  if (!url.startsWith("http://") && !url.startsWith("https://")) {
    errorMsg.textContent = "Please enter a valid URL starting with http:// or https://";
    errorMsg.classList.remove("hidden");
    return;
  }

  // Week 1 simulated short URL (will connect to API Gateway + Lambda in Week 2)
  const code = generateShortCode(6);
  const simulatedShortUrl = `${window.location.origin}/#${code}`;

  shortUrlLink.href = url;
  shortUrlLink.textContent = simulatedShortUrl;
  resultBox.classList.remove("hidden");
});

copyBtn.addEventListener("click", async function () {
  const textToCopy = shortUrlLink.textContent;
  await navigator.clipboard.writeText(textToCopy);
  copyFeedback.textContent = "Copied to clipboard!";
});
