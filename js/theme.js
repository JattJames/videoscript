(function () {
	"use strict";

	function preferredTheme() {
		try {
			var stored = localStorage.getItem("vs-theme");
			if (stored === "dark" || stored === "light") return stored;
		} catch (err) {}
		if (window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches) {
			return "dark";
		}
		return "light";
	}

	function applyTheme(theme) {
		var next = theme === "dark" ? "dark" : "light";
		var root = document.documentElement;
		root.setAttribute("data-bs-theme", next);
		root.setAttribute("data-theme", next);
		try { localStorage.setItem("vs-theme", next); } catch (err) {}
		var icon = document.querySelector(".vs-theme-icon");
		if (icon) icon.textContent = next === "dark" ? "\u263E" : "\u263C";
		var btn = document.querySelector(".vs-theme-toggle");
		if (btn) btn.setAttribute("aria-pressed", next === "dark" ? "true" : "false");
	}

	applyTheme(preferredTheme());

	document.addEventListener("click", function (e) {
		var btn = e.target && e.target.closest && e.target.closest(".vs-theme-toggle");
		if (!btn) return;
		e.preventDefault();
		var current = document.documentElement.getAttribute("data-bs-theme") === "dark" ? "dark" : "light";
		applyTheme(current === "dark" ? "light" : "dark");
	});

	function applyQuotaWidths() {
		var fills = document.querySelectorAll(".vs-quota-fill[data-quota-percent]");
		for (var i = 0; i < fills.length; i++) {
			var pct = parseInt(fills[i].getAttribute("data-quota-percent"), 10);
			if (isNaN(pct)) pct = 0;
			if (pct < 0) pct = 0;
			if (pct > 100) pct = 100;
			fills[i].style.width = pct + "%";
		}
	}
	if (document.readyState === "loading") {
		document.addEventListener("DOMContentLoaded", applyQuotaWidths);
	} else {
		applyQuotaWidths();
	}

	document.addEventListener("error", function (e) {
		var img = e.target;
		if (!img || img.tagName !== "IMG") return;
		if (img.getAttribute("data-fallback") !== "1") return;
		img.removeAttribute("data-fallback");
		img.src = (img.getAttribute("data-fallback-src") || "images/fon02.png");
	}, true);
})();
