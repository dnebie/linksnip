const API_BASE_URL = "https://s5bgykwe6i.execute-api.eu-north-1.amazonaws.com";

const form = document.getElementById("shorten-form");
const longUrlInput = document.getElementById("long-url");
const customAliasInput = document.getElementById("custom-alias");
const errorMsg = document.getElementById("error-msg");
const resultBox = document.getElementById("result-box");
const shortUrlLink = document.getElementById("short-url");
const statsQuickLink = document.getElementById("stats-quick-link");
const copyBtn = document.getElementById("copy-btn");
const copyFeedback = document.getElementById("copy-feedback");

const statsForm = document.getElementById("stats-form");
const statsCodeInput = document.getElementById("stats-code");
const statsErrorMsg = document.getElementById("stats-error-msg");
const statsResult = document.getElementById("stats-result");
const statCodeVal = document.getElementById("stat-code-val");
const statLongUrl = document.getElementById("stat-long-url");
const statCreatedAt = document.getElementById("stat-created-at");
const statClicks = document.getElementById("stat-clicks");

form.addEventListener("submit", async function (event) {
  event.preventDefault();
  errorMsg.classList.add("hidden");
  copyFeedback.textContent = "";

  const url = longUrlInput.value.trim();
  const alias = customAliasInput.value.trim();

  if (!url) {
    errorMsg.textContent = "Please enter a URL.";
    errorMsg.classList.remove("hidden");
    return;
  }

  if (alias && !/^[a-zA-Z0-9-]{3,20}$/.test(alias)) {
    errorMsg.textContent = "Alias must be 3–20 characters (letters, numbers, and dashes only).";
    errorMsg.classList.remove("hidden");
    return;
  }

  const payload = { url };
  if (alias) {
    payload.alias = alias;
  }

  try {
    const response = await fetch(`${API_BASE_URL}/shorten`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payload)
    });

    const data = await response.json();

    if (!response.ok) {
      throw new Error(data.error || "Failed to shorten URL");
    }

    shortUrlLink.href = data.shortUrl;
    shortUrlLink.textContent = data.shortUrl;

    const statsEndpoint = `${API_BASE_URL}/stats/${data.code}`;
    statsQuickLink.textContent = statsEndpoint;
    statsQuickLink.dataset.code = data.code;

    resultBox.classList.remove("hidden");
  } catch (err) {
    errorMsg.textContent = `Error: ${err.message}`;
    errorMsg.classList.remove("hidden");
  }
});

statsQuickLink.addEventListener("click", function (event) {
  event.preventDefault();
  const code = statsQuickLink.dataset.code;
  if (code) {
    statsCodeInput.value = code;
    document.getElementById("stats-section").scrollIntoView({ behavior: "smooth" });
    fetchStats(code);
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

async function fetchStats(rawInput) {
  statsErrorMsg.classList.add("hidden");
  statsResult.classList.add("hidden");

  // Permet de coller soit le code seul ("abc123") soit l'URL courte complète
  let code = rawInput.trim();
  if (code.includes("/")) {
    code = code.replace(/\/+$/, "").split("/").pop();
  }

  if (!code) {
    statsErrorMsg.textContent = "Please enter a short code.";
    statsErrorMsg.classList.remove("hidden");
    return;
  }

  try {
    const response = await fetch(`${API_BASE_URL}/stats/${encodeURIComponent(code)}`);
    const data = await response.json();

    if (!response.ok) {
      throw new Error(data.error || "Failed to retrieve stats");
    }

    statCodeVal.textContent = data.code;
    statLongUrl.href = data.longUrl;
    statLongUrl.textContent = data.longUrl;
    statCreatedAt.textContent = data.createdAt
      ? new Date(data.createdAt).toLocaleString()
      : "N/A";
    statClicks.textContent = data.clicks ?? 0;

    statsResult.classList.remove("hidden");
  } catch (err) {
    statsErrorMsg.textContent = `Error: ${err.message}`;
    statsErrorMsg.classList.remove("hidden");
  }
}

statsForm.addEventListener("submit", function (event) {
  event.preventDefault();
  fetchStats(statsCodeInput.value);
});
