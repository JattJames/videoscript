<cfset tick = GetTickCount()>
<cfset getbyTag = application.yt.getVideosByCategoriesKeywords('keywords=#url.tagName#')>
<cfset tock = GetTickCount()>
<cfset _searchtime = (tock - tick) / 1000>

<cfoutput><div class="mb-3"><span class="text-muted small">Tag: <strong>#encodeForHtml(url.tagname)#</strong> &middot; Fetched in #_searchtime#s</span></div></cfoutput>

<cfif getbyTag.recordCount>
  <div class="row vs-video-grid g-3 mb-4">
    <cfoutput query="getbyTag">
      <div class="col-6 col-md-4 col-lg-3"><cfinclude template="includes/_video_card.cfm"></div>
    </cfoutput>
  </div>
  <cfoutput><p class="small text-muted">Try <a href="results.cfm?searchvideos=#encodeForUrl(trim(url.tagname))#&action=go">Search</a> for more.</p></cfoutput>
<cfelse>
  <div class="text-center py-5">
    <img src="images/smilo.png" alt="" class="mb-2 vs-empty-img">
    <cfoutput>
    <p class="text-muted">No videos found for tag <strong>#encodeForHtml(url.tagname)#</strong>.</p>
    <p class="small"><a href="results.cfm?searchvideos=#encodeForUrl(trim(url.tagname))#&action=go">Search for &quot;#encodeForHtml(url.tagname)#&quot;</a></p>
    </cfoutput>
  </div>
</cfif>
