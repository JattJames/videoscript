<cfset tick = GetTickCount()>
<cfset mostrecent = application.yt.getRecentlyFeaturedVideos(1, 50)>
<cfset tock = GetTickCount()>
<cfset _searchtime = (tock - tick) / 1000>
<cfoutput>
<div class="mb-3"><span class="text-muted small">Fetched in <strong>#_searchtime#</strong>s</span></div>
</cfoutput>
<cfif mostrecent.recordCount>
  <cfinclude template="paging.cfm">
  <p class="text-center small text-muted mb-2">Displaying #pagination.getStartRow()# to #pagination.getMaxRows()# of #mostrecent.total#</p>
  <cfoutput>#pagination.getRenderedHTML()#</cfoutput>
  <div class="row vs-video-grid g-3 mb-4">
    <cfoutput query="mostrecent" startrow="#pagination.getStartRow()#" maxrows="#pagination.getMaxRows()#">
      <div class="col-6 col-md-4 col-lg-3"><cfinclude template="includes/_video_card.cfm"></div>
    </cfoutput>
  </div>
<cfelse>
  <div class="text-center py-5">
    <img src="images/smilo.png" alt="" class="mb-2 vs-empty-img">
    <p class="text-muted">No featured videos found.</p>
  </div>
</cfif>
