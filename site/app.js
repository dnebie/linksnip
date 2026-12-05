const API_BASE_URL = "https://s5bgykwe6i.execute-api.eu-north-1.amazonaws.com"
const form = document.getElementById("shorten-form");
const longUrlInput = document.getElementById("long-url");
const errorMsg = document.getElementById("error-msg");
const resultBox = document.getElementById("result-box");
const shortUrlLink = document.getElementById("short-url");
const copyBtn = document.getElementById("copy-btn");
const copyFeedback = document.getElementById("copy-feedback");

form.addEventListener("submit", async function (event) {
  event.preventDefault();
  errorMsg.classList.add("hidden");
  copyFeedback.textContent = "";

  const url = longUrlInput.value.trim();
  if (!url.startsWith("http://") && !url.startsWith("https://")) {
    errorMsg.textContent = "Please enter a valid URL starting with http:// or https://";
    errorMsg.classList.remove("hidden");
    return;
  }

  try {
    const response = await fetch(`${API_BASE_URL}/shorten`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ url: url })
    });

    const data = await response.json();

    if (!response.ok) {
      throw new Error(data.error || "Failed to shorten URL");
    }

    shortUrlLink.href = data.shortUrl;
    shortUrlLink.textContent = data.shortUrl;
    resultBox.classList.remove("hidden");
  } catch (err) {
    errorMsg.textContent = `Error: ${err.message}`;
    errorMsg.classList.remove("hidden");
  }
});

copyBtn.addEventListener("click", async function () {
  const textToCopy = shortUrlLink.textContent;
  try {
    await navigator.clipboard.writeText(textToCopy);
  } catch (err) {
    const tempInput = document.createElement("textarea");
    tempInput.value = textToCopy;
    document.body.appendChild(tempInput);
    tempInput.select();
    document.execCommand("copy");
    document.body.removeChild(tempInput);
  }
  copyFeedback.textContent = "Copied to clipboard!";
});
