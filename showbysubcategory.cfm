<cfset tick = GetTickCount()>
<cfset ModifycatName = Replace(url.subcatname,"%20","+","All")>
<cfset showus = application.yt.getVideosByCategoriesKeywords(categories=ModifycatName)>
<cfset tock = GetTickCount()>
<cfset _searchtime = (tock - tick) / 1000>

<cfoutput><div class="mb-3"><span class="text-muted small">Subcategory: <strong>#encodeForHtml(url.subcatname)#</strong> &middot; Fetched in #_searchtime#s</span></div></cfoutput>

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
    <cfoutput>
    <p class="text-muted">No videos found for subcategory <strong>#encodeForHtml(url.subcatname)#</strong>.</p>
    <p class="small"><a href="results.cfm?searchvideos=#encodeForUrl(trim(url.subcatname))#&action=go">Search for &quot;#encodeForHtml(url.subcatname)#&quot;</a></p>
    </cfoutput>
  </div>
</cfif>
