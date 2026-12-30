<cfparam name="calendarPicker" default="false">
<cfif calendarPicker>
<div class="card mb-0 vs-calendar" data-vs-calendar data-cal-mode="picker" data-cal-counts="1" data-endpoint="<cfoutput>#encodeForHtmlAttribute(request.absoluteURL)#</cfoutput>calendar.cfm" data-from="published_after" data-to="published_before" data-picking="published_after">
  <div class="card-body">
    <div class="row g-2 mb-3">
      <div class="col-md-6">
        <label for="published_after_display" class="form-label">Published after</label>
        <div class="input-group">
          <input type="text" class="form-control" id="published_after_display" value="<cfoutput>#encodeForHtmlAttribute(url.published_after)#</cfoutput>" readonly placeholder="Select start date" data-date-display="published_after" autocomplete="off">
          <button type="button" class="btn btn-outline-secondary" data-cal-open="published_after" aria-label="Choose published after date">Calendar</button>
        </div>
        <input type="hidden" name="published_after" id="published_after" value="<cfoutput>#encodeForHtmlAttribute(url.published_after)#</cfoutput>">
      </div>
      <div class="col-md-6">
        <label for="published_before_display" class="form-label">Published before</label>
        <div class="input-group">
          <input type="text" class="form-control" id="published_before_display" value="<cfoutput>#encodeForHtmlAttribute(url.published_before)#</cfoutput>" readonly placeholder="Select end date" data-date-display="published_before" autocomplete="off">
          <button type="button" class="btn btn-outline-secondary" data-cal-open="published_before" aria-label="Choose published before date">Calendar</button>
        </div>
        <input type="hidden" name="published_before" id="published_before" value="<cfoutput>#encodeForHtmlAttribute(url.published_before)#</cfoutput>">
      </div>
    </div>
    <div class="vs-cal-nav">
      <button type="button" class="btn btn-sm btn-outline-secondary" data-cal-prev aria-label="Previous month">&lsaquo;</button>
      <strong class="vs-cal-title"></strong>
      <button type="button" class="btn btn-sm btn-outline-secondary" data-cal-next aria-label="Next month">&rsaquo;</button>
    </div>
    <div class="vs-cal-grid"></div>
    <p class="small text-muted mt-2 mb-2">Pick a start date, then an end date.</p>
    <div class="d-flex justify-content-between">
      <button type="button" class="btn btn-sm btn-link" data-cal-clear>Clear</button>
      <span class="small text-muted vs-cal-picking"></span>
    </div>
  </div>
</div>
<cfelse>
<div class="card mb-3 vs-calendar" data-vs-calendar data-cal-popup="1" data-cal-counts="1" data-endpoint="<cfoutput>#encodeForHtmlAttribute(request.absoluteURL)#</cfoutput>calendar.cfm">
  <div class="card-header">Calendar</div>
  <div class="card-body">
    <div class="vs-cal-nav">
      <button type="button" class="btn btn-sm btn-outline-secondary" data-cal-prev aria-label="Previous month">&lsaquo;</button>
      <strong class="vs-cal-title"></strong>
      <button type="button" class="btn btn-sm btn-outline-secondary" data-cal-next aria-label="Next month">&rsaquo;</button>
    </div>
    <div class="vs-cal-grid"></div>
    <p class="small text-danger mt-2 mb-0 vs-cal-help"></p>
  </div>
</div>
<div class="modal fade" id="vsCalDayModal" tabindex="-1" aria-labelledby="vsCalDayTitle" aria-hidden="true">
  <div class="modal-dialog modal-dialog-scrollable">
    <div class="modal-content">
      <div class="modal-header">
        <h5 class="modal-title" id="vsCalDayTitle">Videos added</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
      </div>
      <div class="modal-body" id="vsCalDayBody"></div>
      <div class="modal-footer">
        <button type="button" class="btn btn-secondary btn-sm" data-bs-dismiss="modal">Close</button>
      </div>
    </div>
  </div>
</div>
</cfif>
<cfset calendarPicker = false>
