<cftry>
    <cfset quotaStatus = application.yt.getQuotaStatus()>
    <cfcatch>
        <cfset quotaStatus = {
            quota=0, used=0, remaining=0, percent=0,
            isExceeded=false, color="secondary", label="N/A", resetDate=""
        }>
    </cfcatch>
</cftry>
<cfset _pct = min(100, val(quotaStatus.percent))>
<cfset _fillClass = "is-low">
<cfif _pct GTE 90>
    <cfset _fillClass = "is-high">
<cfelseif _pct GTE 80>
    <cfset _fillClass = "is-warn">
<cfelseif _pct GTE 60>
    <cfset _fillClass = "is-mid">
</cfif>
<cfoutput>
<cfif quotaStatus.isExceeded>
<div id="quotaOverlay" class="vs-overlay vs-quota-overlay position-fixed top-0 start-0 w-100 h-100 d-flex align-items-center justify-content-center">
    <div class="card vs-overlay-card shadow-lg p-4 mx-3 text-center">
        <h2 class="h4 text-danger mb-3">#encodeForHtml(request.videoSourceLabel)# API Limit Reached</h2>
        <p>The daily API quota of <strong>#numberFormat(quotaStatus.quota)# requests</strong> has been reached for today.</p>
        <p>Quota resets on <strong>#encodeForHtml(quotaStatus.resetDate)#</strong>.</p>
        <div class="bg-light rounded p-3">
            <div class="small text-muted mb-2">Today's Usage</div>
            <div class="fs-3 fw-bold text-danger">#numberFormat(quotaStatus.used)# / #numberFormat(quotaStatus.quota)#</div>
        </div>
    </div>
</div>
</cfif>

<cfif quotaStatus.quota GT 0>
<div id="youtubeQuotaBar" class="vs-quota-bar">
    <span class="fw-bold">#encodeForHtml(request.videoSourceLabel)# API</span>
    <div class="vs-quota-track">
        <div class="vs-quota-fill #_fillClass#" data-quota-percent="#_pct#"></div>
    </div>
    <span>
        <strong>#numberFormat(quotaStatus.used)#</strong>
        <span class="text-muted">/ #numberFormat(quotaStatus.quota)#</span>
    </span>
    <span class="badge text-bg-#encodeForHtmlAttribute(quotaStatus.color)#">#quotaStatus.percent#% - #encodeForHtml(quotaStatus.label)#</span>
    <span class="text-muted">#numberFormat(quotaStatus.remaining)# left</span>
    <span class="text-muted">Resets #encodeForHtml(quotaStatus.resetDate)#</span>
</div>
</cfif>
</cfoutput>
