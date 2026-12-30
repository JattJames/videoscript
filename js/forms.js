(function () {
	"use strict";

	function wordCount(text) {
		var trimmed = (text || "").replace(/<[^>]+>/g, " ").replace(/\s+/g, " ").trim();
		if (!trimmed) return 0;
		return trimmed.split(" ").length;
	}

	function updateCounter(field) {
		if (!field) return;
		var wrap = field.closest(".vs-field-wrap") || field.parentNode;
		var counter = wrap ? wrap.querySelector(".vs-char-count") : null;
		if (!counter) return;
		var maxLen = parseInt(field.getAttribute("data-maxlength") || field.getAttribute("maxlength") || "0", 10);
		var maxWords = parseInt(field.getAttribute("data-maxwords") || "0", 10);
		var value = field.value || "";
		if (field._vsEditor && typeof field._vsEditor.getContent === "function") {
			value = field._vsEditor.getContent({ format: "text" }) || "";
		}
		var chars = value.length;
		var words = wordCount(value);
		var text = chars + (maxLen > 0 ? " / " + maxLen : "") + " characters · " + words + (maxWords > 0 ? " / " + maxWords : "") + " words";
		counter.textContent = text;
		counter.classList.toggle("text-danger", (maxLen > 0 && chars > maxLen) || (maxWords > 0 && words > maxWords));
	}

	function bindCounters() {
		var fields = document.querySelectorAll("textarea[data-count], textarea[maxlength], textarea.vs-rich-text");
		for (var i = 0; i < fields.length; i++) {
			(function (field) {
				updateCounter(field);
				field.addEventListener("input", function () { updateCounter(field); });
			})(fields[i]);
		}
	}

	function bindValidation() {
		var forms = document.querySelectorAll("form.needs-validation");
		Array.prototype.forEach.call(forms, function (form) {
			form.addEventListener("submit", function (event) {
				if (window.tinymce) {
					try { window.tinymce.triggerSave(); } catch (err) {}
				}
				if (!form.checkValidity()) {
					event.preventDefault();
					event.stopPropagation();
				}
				form.classList.add("was-validated");
			}, false);
		});
	}

	function isoDate(d) {
		var m = d.getMonth() + 1;
		var day = d.getDate();
		return d.getFullYear() + "-" + (m < 10 ? "0" : "") + m + "-" + (day < 10 ? "0" : "") + day;
	}

	function dateField(id) {
		return document.getElementById(id);
	}

	function setDateField(id, value) {
		var hidden = dateField(id);
		var display = document.querySelector('[data-date-display="' + id + '"]');
		if (hidden) hidden.value = value || "";
		if (display) display.value = value || "";
	}

	function swapDateFields(fromId, toId) {
		var fromInput = dateField(fromId);
		var toInput = dateField(toId);
		if (!fromInput || !toInput || !fromInput.value || !toInput.value) return;
		if (fromInput.value > toInput.value) {
			var tmp = fromInput.value;
			setDateField(fromId, toInput.value);
			setDateField(toId, tmp);
		}
	}

	var monthData = {};
	var monthPending = {};

	function escapeHtml(value) {
		return String(value == null ? "" : value)
			.replace(/&/g, "&amp;")
			.replace(/</g, "&lt;")
			.replace(/>/g, "&gt;")
			.replace(/"/g, "&quot;");
	}

	function monthKey(year, month) {
		return String(year) + "-" + String(month);
	}

	function dayRecord(year, month, stamp) {
		var pack = monthData[monthKey(year, month)];
		if (!pack || !pack.days) return null;
		for (var i = 0; i < pack.days.length; i++) {
			if (pack.days[i].date === stamp) return pack.days[i];
		}
		return null;
	}

	function paintCounts(root) {
		var year = parseInt(root.getAttribute("data-year"), 10);
		var month = parseInt(root.getAttribute("data-month"), 10);
		var buttons = root.querySelectorAll(".vs-cal-day");
		for (var i = 0; i < buttons.length; i++) {
			var stamp = buttons[i].getAttribute("data-date");
			var rec = dayRecord(year, month, stamp);
			var badge = buttons[i].querySelector(".vs-cal-count");
			if (!rec) {
				if (badge) badge.remove();
				continue;
			}
			if (!badge) {
				badge = document.createElement("span");
				badge.className = "vs-cal-count";
				buttons[i].appendChild(badge);
			}
			badge.textContent = rec.capped ? (rec.count + "+") : String(rec.count);
			buttons[i].setAttribute("aria-label", stamp + ", " + badge.textContent + " videos");
		}
	}

	function loadMonthCounts(root) {
		if (root.getAttribute("data-cal-counts") !== "1") return;
		var year = parseInt(root.getAttribute("data-year"), 10);
		var month = parseInt(root.getAttribute("data-month"), 10);
		var key = monthKey(year, month);
		if (monthData[key]) {
			paintCounts(root);
			return;
		}
		if (monthPending[key]) return;
		var endpoint = root.getAttribute("data-endpoint") || "calendar.cfm";
		monthPending[key] = true;
		root.classList.add("is-loading");
		fetch(endpoint + "?year=" + encodeURIComponent(year) + "&month=" + encodeURIComponent(month), {
			headers: { "X-Requested-With": "XMLHttpRequest" }
		})
			.then(function (r) {
				if (!r.ok) throw new Error("calendar");
				return r.json();
			})
			.then(function (data) {
				monthPending[key] = false;
				var days = data && (data.days || data.DAYS);
				var ok = data && (data.ok !== false && data.OK !== false);
				if (!ok || !days) throw new Error("calendar");
				monthData[key] = { days: days.map(function (day) {
					return {
						date: day.date || day.DATE,
						count: day.count || day.COUNT || 0,
						capped: !!(day.capped || day.CAPPED),
						categories: (day.categories || day.CATEGORIES || []).map(function (cat) {
							return { name: cat.name || cat.NAME, count: cat.count || cat.COUNT || 0 };
						}),
						videos: (day.videos || day.VIDEOS || []).map(function (video) {
							return {
								id: video.id || video.ID,
								title: video.title || video.TITLE,
								category: video.category || video.CATEGORY,
								author: video.author || video.AUTHOR
							};
						})
					};
				}) };
				var calendars = document.querySelectorAll("[data-vs-calendar]");
				for (var i = 0; i < calendars.length; i++) {
					calendars[i].classList.remove("is-loading");
					if (parseInt(calendars[i].getAttribute("data-year"), 10) === year && parseInt(calendars[i].getAttribute("data-month"), 10) === month) {
						paintCounts(calendars[i]);
					}
				}
			})
			.catch(function () {
				monthPending[key] = false;
				root.classList.remove("is-loading");
				var help = root.querySelector(".vs-cal-help");
				if (help) help.textContent = "Could not load video counts.";
			});
	}

	function openDayPopup(stamp) {
		var modalEl = document.getElementById("vsCalDayModal");
		var body = document.getElementById("vsCalDayBody");
		var title = document.getElementById("vsCalDayTitle");
		if (!modalEl || !body || !title) return;
		var parts = stamp.split("-");
		var rec = dayRecord(parseInt(parts[0], 10), parseInt(parts[1], 10), stamp);
		title.textContent = "Videos added on " + stamp;
		if (!rec) {
			body.innerHTML = "<p class=\"mb-0\">Counts are still loading for this day.</p>";
		} else if (!rec.count) {
			body.innerHTML = "<p class=\"mb-0\">No videos were found for this day.</p>";
		} else {
			var html = "<p class=\"mb-2\"><strong>" + escapeHtml(rec.capped ? rec.count + "+" : rec.count) + "</strong> newest videos found.</p>";
			for (var c = 0; c < rec.categories.length; c++) {
				var cat = rec.categories[c];
				html += "<div class=\"vs-cal-cat\"><span>" + escapeHtml(cat.name) + "</span><strong>" + escapeHtml(cat.count) + "</strong></div>";
				html += "<ul class=\"vs-cal-video-list\">";
				for (var v = 0; v < rec.videos.length; v++) {
					if (rec.videos[v].category !== cat.name) continue;
					html += "<li><a href=\"videos.cfm?action=show&ID=" + encodeURIComponent(rec.videos[v].id) + "\">" + escapeHtml(rec.videos[v].title) + "</a></li>";
				}
				html += "</ul>";
			}
			body.innerHTML = html;
		}
		if (window.bootstrap && bootstrap.Modal) {
			bootstrap.Modal.getOrCreateInstance(modalEl).show();
		}
	}

	function renderCalendar(root) {
		var isPicker = root.getAttribute("data-cal-mode") === "picker";
		var fromId = root.getAttribute("data-from") || "published_after";
		var toId = root.getAttribute("data-to") || "published_before";
		var fromInput = isPicker ? dateField(fromId) : null;
		var toInput = isPicker ? dateField(toId) : null;
		var selectedFrom = fromInput ? fromInput.value : "";
		var selectedTo = toInput ? toInput.value : "";
		var viewYear = parseInt(root.getAttribute("data-year"), 10);
		var viewMonth = parseInt(root.getAttribute("data-month"), 10);
		if (!viewYear || !viewMonth) {
			var seed = selectedFrom || selectedTo;
			var now = seed ? new Date(seed + "T00:00:00") : new Date();
			if (isNaN(now.getTime())) now = new Date();
			viewYear = now.getFullYear();
			viewMonth = now.getMonth() + 1;
		}
		root.setAttribute("data-year", String(viewYear));
		root.setAttribute("data-month", String(viewMonth));

		var title = root.querySelector(".vs-cal-title");
		var grid = root.querySelector(".vs-cal-grid");
		if (!title || !grid) return;

		var first = new Date(viewYear, viewMonth - 1, 1);
		var startPad = first.getDay();
		var daysInMonth = new Date(viewYear, viewMonth, 0).getDate();
		var monthName = first.toLocaleString(undefined, { month: "long", year: "numeric" });
		title.textContent = monthName;

		var html = "";
		var labels = ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"];
		for (var h = 0; h < labels.length; h++) {
			html += '<span class="vs-cal-dow">' + labels[h] + "</span>";
		}
		for (var p = 0; p < startPad; p++) {
			html += '<span class="vs-cal-empty"></span>';
		}
		var todayStamp = isoDate(new Date());
		for (var d = 1; d <= daysInMonth; d++) {
			var stamp = isoDate(new Date(viewYear, viewMonth - 1, d));
			var cls = "vs-cal-day";
			if (stamp === selectedFrom || stamp === selectedTo) cls += " is-selected";
			else if (selectedFrom && selectedTo && stamp > selectedFrom && stamp < selectedTo) cls += " is-in-range";
			if (stamp > todayStamp) {
				html += '<button type="button" class="' + cls + ' is-disabled" data-date="' + stamp + '" disabled>' + d + "</button>";
			} else {
				html += '<button type="button" class="' + cls + '" data-date="' + stamp + '">' + d + "</button>";
			}
		}
		grid.innerHTML = html;
		loadMonthCounts(root);
		var pickingLabel = root.querySelector(".vs-cal-picking");
		if (pickingLabel) {
			var picking = root.getAttribute("data-picking") || fromId;
			pickingLabel.textContent = picking === toId ? "Selecting end date" : "Selecting start date";
		}
	}

	function renderAllCalendars() {
		var calendars = document.querySelectorAll("[data-vs-calendar]");
		for (var i = 0; i < calendars.length; i++) {
			renderCalendar(calendars[i]);
		}
	}

	function bindCalendars() {
		var calendars = document.querySelectorAll("[data-vs-calendar]");
		for (var i = 0; i < calendars.length; i++) {
			(function (root) {
				renderCalendar(root);
				root.addEventListener("click", function (e) {
					var openBtn = e.target.closest("[data-cal-open]");
					var display = e.target.closest("[data-date-display]");
					var prev = e.target.closest("[data-cal-prev]");
					var next = e.target.closest("[data-cal-next]");
					var day = e.target.closest(".vs-cal-day");
					var clearBtn = e.target.closest("[data-cal-clear]");
					var fromId = root.getAttribute("data-from") || "published_after";
					var toId = root.getAttribute("data-to") || "published_before";
					var isPicker = root.getAttribute("data-cal-mode") === "picker";
					if (openBtn) {
						e.preventDefault();
						root.setAttribute("data-picking", openBtn.getAttribute("data-cal-open") || fromId);
						renderCalendar(root);
						return;
					}
					if (display) {
						root.setAttribute("data-picking", display.getAttribute("data-date-display") || fromId);
						renderCalendar(root);
						return;
					}
					if (clearBtn) {
						e.preventDefault();
						setDateField(fromId, "");
						setDateField(toId, "");
						renderAllCalendars();
						return;
					}
					if (prev || next) {
						e.preventDefault();
						var y = parseInt(root.getAttribute("data-year"), 10);
						var m = parseInt(root.getAttribute("data-month"), 10);
						if (prev) { m -= 1; if (m < 1) { m = 12; y -= 1; } }
						if (next) { m += 1; if (m > 12) { m = 1; y += 1; } }
						root.setAttribute("data-year", String(y));
						root.setAttribute("data-month", String(m));
						renderCalendar(root);
						return;
					}
					if (!day) return;
					e.preventDefault();
					var stamp = day.getAttribute("data-date");
					if (root.getAttribute("data-cal-popup") === "1") {
						openDayPopup(stamp);
						return;
					}
					if (!isPicker) return;
					var fromInput = dateField(fromId);
					var toInput = dateField(toId);
					if (!fromInput || !toInput) return;
					var picking = root.getAttribute("data-picking") || fromId;
					setDateField(picking, stamp);
					swapDateFields(fromId, toId);
					root.setAttribute("data-picking", picking === fromId ? toId : fromId);
					renderAllCalendars();
				});
			})(calendars[i]);
		}
		var forms = document.querySelectorAll("form.advsearch-form");
		Array.prototype.forEach.call(forms, function (form) {
			form.addEventListener("submit", function () {
				swapDateFields("published_after", "published_before");
			});
		});
	}

	function bindConfirmForms() {
		document.addEventListener("submit", function (e) {
			var form = e.target;
			if (!form || !form.getAttribute) return;
			var msg = form.getAttribute("data-confirm");
			if (!msg) return;
			if (!window.confirm(msg)) {
				e.preventDefault();
			}
		});
	}

	function initTinyMce(rich) {
		var fields = document.querySelectorAll("textarea.vs-rich-text");
		if (!fields.length || !window.tinymce) return;
		var base = document.body.getAttribute("data-tinymce-base") || "";
		if (!base) {
			var tm = document.querySelector('script[src*="tinymce"]');
			if (tm && tm.src) base = tm.src.replace(/\/tinymce(\.min)?\.js.*$/, "");
		}
		window.tinymce.init({
			selector: "textarea.vs-rich-text",
			license_key: "gpl",
			base_url: base,
			suffix: ".min",
			menubar: false,
			branding: false,
			height: rich ? 280 : 180,
			plugins: rich ? "lists link" : "",
			toolbar: rich ? "undo redo | bold italic underline | bullist numlist | link | removeformat" : "undo redo | bold italic | removeformat",
			skin: document.documentElement.getAttribute("data-bs-theme") === "dark" ? "oxide-dark" : "oxide",
			content_css: document.documentElement.getAttribute("data-bs-theme") === "dark" ? "dark" : "default",
			setup: function (editor) {
				editor.on("init", function () {
					var el = editor.getElement();
					if (el) el._vsEditor = editor;
					updateCounter(el);
				});
				editor.on("change keyup input", function () {
					updateCounter(editor.getElement());
				});
			}
		});
	}

	function bindEditorToggle() {
		var toggle = document.querySelector("[data-editor-toggle]");
		if (!toggle) return;
		var rich = true;
		try {
			rich = localStorage.getItem("vs-editor-mode") !== "simple";
		} catch (err) {}
		toggle.checked = rich;
		toggle.addEventListener("change", function () {
			rich = !!toggle.checked;
			try { localStorage.setItem("vs-editor-mode", rich ? "rich" : "simple"); } catch (err) {}
			if (window.tinymce) {
				window.tinymce.remove("textarea.vs-rich-text");
			}
			initTinyMce(rich);
		});
		if (document.querySelector("textarea.vs-rich-text")) {
			if (window.tinymce) {
				initTinyMce(rich);
			} else {
				window.addEventListener("load", function () { initTinyMce(rich); });
			}
		}
	}

	function init() {
		bindValidation();
		bindCounters();
		bindCalendars();
		bindConfirmForms();
		bindEditorToggle();
	}

	if (document.readyState === "loading") {
		document.addEventListener("DOMContentLoaded", init);
	} else {
		init();
	}
})();
