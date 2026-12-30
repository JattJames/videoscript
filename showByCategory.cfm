<cfset tick = GetTickCount()>
<cfset ModifycatName = Replace(url.catname,"%20","+","All")>
<cfset showus = application.yt.getVideosByCategoriesKeywords(categories=ModifycatName)>
<cfset tock = GetTickCount()>
<cfset _searchtime = (tock - tick) / 1000>

<cfoutput><div class="mb-3"><span class="text-muted small">Category: <strong>#encodeForHtml(url.catname)#</strong> &middot; Fetched in #_searchtime#s</span></div></cfoutput>

<cfif showus.recordCount>
  <cfinclude template="paging.cfm">
  <cfoutput><p class="text-center small text-muted mb-2">Displaying #pagination.getStartRow()# to #pagination.getMaxRows()# of #showus.total#</p></cfoutput>
  <cfoutput>#pagination.getRenderedHTML()#</cfoutput>
  <div class="row vs-video-grid g-3 mb-4">
    <cfoutput query="showus" startrow="#pagination.getStartRow()#" maxrows="#pagination.getMaxRows()#">
      <div class="col-6 col-md-4 col-lg-3"><cfinclude template="includes/_video_card.cfm"></div>
    </cfoutput>
  </div>
<cfelse>
  <div class="text-center py-5">
    <img src="images/smilo.png" alt="" class="mb-2 vs-empty-img">
    <cfoutput><p class="text-muted">No videos found under category <strong>#encodeForHtml(url.catname)#</strong>.</p></cfoutput>
  </div>
</cfif>
