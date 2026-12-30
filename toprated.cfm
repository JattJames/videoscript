<cfif isDefined('url.time')>
  <cfset toprated = application.yt.getTopRatedVideos(url.time, 1, 50)>
<cfelse>
  <cfset toprated = application.yt.getTopRatedVideos("", 1, 50)>
</cfif>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3">
  <span class="text-muted small">Top rated videos</span>
  <div class="nav nav-pills">
    <a class="nav-link" href="videos.cfm?action=toprated&time=today">Today</a>
    <a class="nav-link" href="videos.cfm?action=toprated&time=this_week">This week</a>
    <a class="nav-link" href="videos.cfm?action=toprated&time=this_month">This month</a>
    <a class="nav-link" href="videos.cfm?action=toprated&time=all_time">All time</a>
  </div>
</div>

<cfif toprated.recordCount>
  <cfinclude template="paging.cfm">
  <cfoutput><p class="text-center small text-muted mb-2">Displaying #pagination.getStartRow()# to #pagination.getMaxRows()# of #toprated.total#</p></cfoutput>
  <cfoutput>#pagination.getRenderedHTML()#</cfoutput>
  <div class="row vs-video-grid g-3 mb-4">
    <cfoutput query="toprated" startrow="#pagination.getStartRow()#" maxrows="#pagination.getMaxRows()#">
      <div class="col-6 col-md-4 col-lg-3"><cfinclude template="includes/_video_card.cfm"></div>
    </cfoutput>
  </div>
<cfelse>
  <div class="text-center py-5">
    <img src="images/smilo.png" alt="" class="mb-2 vs-empty-img">
    <p class="text-muted">No top rated videos found.</p>
  </div>
</cfif>
