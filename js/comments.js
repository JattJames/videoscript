(function () {
	"use strict";

	var tokens = [""];
	var busy = false;

	function commentsRoot() {
		return document.getElementById("vs-comments");
	}

	function setBusy(root, on) {
		busy = !!on;
		if (!root) return;
		root.classList.toggle("vs-comments-loading", busy);
		var buttons = root.querySelectorAll(".js-comments-prev, .js-comments-next");
		for (var i = 0; i < buttons.length; i++) {
			if (busy) buttons[i].setAttribute("disabled", "disabled");
		}
	}

	function loadPage(pageNum, token) {
		var root = commentsRoot();
		if (!root || busy) return;
		var endpoint = root.getAttribute("data-endpoint") || "comments.cfm";
		var videoId = root.getAttribute("data-video-id") || "";
		if (!videoId) return;
		var url = endpoint + "?videoId=" + encodeURIComponent(videoId) + "&page=" + encodeURIComponent(pageNum);
		if (token) url += "&pageToken=" + encodeURIComponent(token);
		setBusy(root, true);
		fetch(url, { headers: { "X-Requested-With": "XMLHttpRequest" } })
			.then(function (r) {
				if (!r.ok) throw new Error("comments");
				return r.text();
			})
			.then(function (html) {
				var parser = new DOMParser();
				var doc = parser.parseFromString(html, "text/html");
				var next = doc.getElementById("vs-comments");
				if (!next) throw new Error("comments");
				var currentHeading = root.querySelector(".vs-comments-head h6");
				var nextHeading = next.querySelector(".vs-comments-head h6");
				if (currentHeading && nextHeading) nextHeading.textContent = currentHeading.textContent;
				root.replaceWith(next);
				busy = false;
				var box = commentsRoot();
				if (box) box.scrollIntoView({ behavior: "smooth", block: "start" });
			})
			.catch(function () {
				var box = commentsRoot();
				setBusy(box, false);
				if (box) {
					var note = box.querySelector(".vs-comments-status");
					if (note) note.textContent = "Could not load comments.";
				}
			});
	}

	document.addEventListener("click", function (e) {
		var nextBtn = e.target && e.target.closest && e.target.closest(".js-comments-next");
		var prevBtn = e.target && e.target.closest && e.target.closest(".js-comments-prev");
		var root = commentsRoot();
		if (!root || (!nextBtn && !prevBtn)) return;
		e.preventDefault();
		var pageNum = parseInt(root.getAttribute("data-page") || "1", 10);
		if (isNaN(pageNum) || pageNum < 1) pageNum = 1;
		if (nextBtn) {
			var nextToken = root.getAttribute("data-next-token") || "";
			if (!nextToken) return;
			tokens[pageNum] = nextToken;
			loadPage(pageNum + 1, nextToken);
			return;
		}
		if (pageNum <= 1) return;
		loadPage(pageNum - 1, tokens[pageNum - 2] || "");
	});
})();
