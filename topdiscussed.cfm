<cfset tick = GetTickCount()>
<cfif isDefined('url.time')>
  <cfset mostdiscussed = application.yt.getMostDiscussedVideos(url.time, 1, 50)>
<cfelse>
  <cfset mostdiscussed = application.yt.getMostDiscussedVideos("", 1, 50)>
</cfif>
<cfset tock = GetTickCount()>
<cfset _searchtime = (tock - tick) / 1000>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3">
  <span class="text-muted small">Fetched in <strong>#_searchtime#</strong>s</span>
  <div class="nav nav-pills">
    <a class="nav-link" href="videos.cfm?action=topdiscussed&time=today">Today</a>
    <a class="nav-link" href="videos.cfm?action=topdiscussed&time=this_week">This week</a>
    <a class="nav-link" href="videos.cfm?action=topdiscussed&time=this_month">This month</a>
    <a class="nav-link" href="videos.cfm?action=topdiscussed&time=all_time">All time</a>
  </div>
</div>

<cfif mostdiscussed.recordCount>
  <cfinclude template="paging.cfm">
  <cfoutput><p class="text-center small text-muted mb-2">Displaying #pagination.getStartRow()# to #pagination.getMaxRows()# of #mostdiscussed.total#</p></cfoutput>
  <cfoutput>#pagination.getRenderedHTML()#</cfoutput>
  <div class="row vs-video-grid g-3 mb-4">
    <cfoutput query="mostdiscussed" startrow="#pagination.getStartRow()#" maxrows="#pagination.getMaxRows()#">
      <div class="col-6 col-md-4 col-lg-3"><cfinclude template="includes/_video_card.cfm"></div>
    </cfoutput>
  </div>
<cfelse>
  <div class="text-center py-5">
    <img src="images/smilo.png" alt="" class="mb-2 vs-empty-img">
    <p class="text-muted">No videos found.</p>
  </div>
</cfif>
