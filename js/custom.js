/**
 * custom.js - Tabs (YouTube Categories/Playlists) + Playlist Fetch + pagination
 */

(function () {
	"use strict";

	// --- Tab loader (same API as ddajaxtabs for compatibility) ---
	function DdAjaxtabs(tabsContainerId, contentContainerId) {
		this.tabsId = tabsContainerId;
		this.contentId = contentContainerId;
		this.persist = false;
		this.selectedClassTarget = "link";
		this.contentDiv = null;
		this.tabsUl = null;
	}

	DdAjaxtabs.prototype.setpersist = function (val) {
		this.persist = !!val;
	};

	DdAjaxtabs.prototype.setselectedClassTarget = function (target) {
		this.selectedClassTarget = target === "linkparent" ? "linkparent" : "link";
	};

	DdAjaxtabs.prototype.init = function () {
		var self = this;
		this.tabsUl = document.getElementById(this.tabsId);
		this.contentDiv = document.getElementById(this.contentId);
		if (!this.tabsUl || !this.contentDiv) return;

		var links = this.tabsUl.getElementsByTagName("a");
		var key = "ajaxtabs_" + this.tabsId + "_" + this.contentId;

		for (var i = 0; i < links.length; i++) {
			(function (link) {
				link.addEventListener("click", function (e) {
					e.preventDefault();
					var href = link.getAttribute("href");
					if (href) {
						self.load(href, link);
						if (self.persist && typeof localStorage !== "undefined") {
							try { localStorage.setItem(key, href); } catch (err) {}
						}
					}
				});
			})(links[i]);
		}

		if (this.persist && typeof localStorage !== "undefined") {
			try {
				var saved = localStorage.getItem(key);
				if (saved) {
					for (var j = 0; j < links.length; j++) {
						if (links[j].getAttribute("href") === saved) {
							this.load(saved, links[j]);
							return;
						}
					}
				}
			} catch (err) {}
		}

		if (links.length && links[0].getAttribute("href")) {
			this.load(links[0].getAttribute("href"), links[0]);
		}
	};

	DdAjaxtabs.prototype.load = function (url, activeLink) {
		var self = this;
		var links = this.tabsUl.getElementsByTagName("a");

		for (var i = 0; i < links.length; i++) {
			if (this.selectedClassTarget === "linkparent" && links[i].parentNode) {
				links[i].parentNode.classList.remove("selected");
			} else {
				links[i].classList.remove("selected");
			}
		}
		if (activeLink) {
			if (this.selectedClassTarget === "linkparent" && activeLink.parentNode) {
				activeLink.parentNode.classList.add("selected");
			} else {
				activeLink.classList.add("selected");
			}
		}

		this.contentDiv.classList.add("loading");
		this.contentDiv.innerHTML = "<p>Loading...</p>";

		var xhr = new XMLHttpRequest();
		xhr.open("GET", url, true);
		xhr.onreadystatechange = function () {
			if (xhr.readyState === 4) {
				self.contentDiv.classList.remove("loading");
				if (xhr.status === 200) {
					self.contentDiv.innerHTML = xhr.responseText;
				} else {
					self.contentDiv.innerHTML = "<p>Could not load content.</p>";
				}
			}
		};
		xhr.send();
	};

	window.ddajaxtabs = DdAjaxtabs;

	function initProviderTabs() {
		if (!document.getElementById("countrytabs") || !document.getElementById("countrydivcontainer")) return;
		var tabs = new DdAjaxtabs("countrytabs", "countrydivcontainer");
		tabs.setpersist(true);
		tabs.init();
	}
	if (document.readyState === "loading") {
		document.addEventListener("DOMContentLoaded", initProviderTabs);
	} else {
		initProviderTabs();
	}

	// --- Share button: Web Share API or copy URL ---
	document.addEventListener("click", function (e) {
		var shareBtn = e.target && e.target.closest && e.target.closest(".vs-share-btn");
		if (!shareBtn) return;
		e.preventDefault();
		var url = shareBtn.getAttribute("data-url") || window.location.href;
		var title = shareBtn.getAttribute("data-title") || document.title;
		if (navigator.share) {
			navigator.share({ title: title, url: url }).then(function () {
				shareBtn.textContent = "Shared!";
				setTimeout(function () { shareBtn.textContent = "Share"; }, 2000);
			}).catch(function () {});
		} else {
			try {
				navigator.clipboard.writeText(url);
				shareBtn.textContent = "Copied!";
				setTimeout(function () { shareBtn.textContent = "Share"; }, 2000);
			} catch (err) {
				window.prompt("Copy this link:", url);
			}
		}
	});

	// --- Playlist Fetch: load divsource.cfm into #theDiv ---
	document.addEventListener("click", function (e) {
		var btn = e.target.id === "fetchPlaylistBtn" ? e.target : (e.target.closest && e.target.closest("#fetchPlaylistBtn"));
		if (!btn) return;
		e.preventDefault();

		var input = document.getElementById("playlistuser");
		var container = document.getElementById("theDiv");
		if (!input || !container) return;

		var view = (input.value || "").trim();
		var url = "divsource.cfm?view=" + encodeURIComponent(view);
		container.innerHTML = "<p>Loading...</p>";

		var xhr = new XMLHttpRequest();
		xhr.open("GET", url, true);
		xhr.onreadystatechange = function () {
			if (xhr.readyState === 4) {
				if (xhr.status === 200) {
					container.innerHTML = xhr.responseText;
				} else {
					container.innerHTML = "<p>Could not load playlists.</p>";
				}
			}
		};
		xhr.send();
	});

	// --- AJAX pagination: load new page into #vs-main-content without full reload ---
	var mainContent = document.getElementById("vs-main-content");
	if (mainContent) {
		document.addEventListener("click", function (e) {
			var link = e.target && e.target.closest && e.target.closest(".js-ajax-pagination a.page-link[href]");
			if (!link) return;
			var href = link.getAttribute("href");
			if (!href || href === "#") return;
			e.preventDefault();

			var container = document.getElementById("vs-main-content");
			if (!container) return;

			container.classList.add("vs-pagination-loading");
			var base = window.location.pathname.replace(/[^/]+$/, "") || "/";
			if (base !== "/") base = base.replace(/\/$/, "") + "/";
			var fullUrl = href.indexOf("http") === 0 ? href : (href.indexOf("/") === 0 ? window.location.origin + href : window.location.origin + base + href);

			fetch(fullUrl, { headers: { "X-Requested-With": "XMLHttpRequest" } })
				.then(function (r) { return r.text(); })
				.then(function (html) {
					var parser = new DOMParser();
					var doc = parser.parseFromString(html, "text/html");
					var newContent = doc.getElementById("vs-main-content");
					if (newContent) {
						container.innerHTML = newContent.innerHTML;
					}
					container.classList.remove("vs-pagination-loading");
					history.pushState({}, "", fullUrl);
					container.scrollIntoView({ behavior: "smooth", block: "start" });
				})
				.catch(function () {
					window.location.href = href;
				});
		});

		window.addEventListener("popstate", function () {
			var container = document.getElementById("vs-main-content");
			if (!container) return;
			container.classList.add("vs-pagination-loading");
			fetch(window.location.href)
				.then(function (r) { return r.text(); })
				.then(function (html) {
					var parser = new DOMParser();
					var doc = parser.parseFromString(html, "text/html");
					var newContent = doc.getElementById("vs-main-content");
					if (newContent) container.innerHTML = newContent.innerHTML;
					container.classList.remove("vs-pagination-loading");
				});
		});
	}
})();

setInterval(function() {
    fetch('progress_bar.cfm')
        .then(r => r.text())
        .then(html => {
            const parser = new DOMParser();
            const doc = parser.parseFromString(html, 'text/html');
            const newBar = doc.getElementById('youtubeQuotaBar');
            const curBar = document.getElementById('youtubeQuotaBar');
            if (newBar && curBar) curBar.outerHTML = newBar.outerHTML;
        });
}, 60000);