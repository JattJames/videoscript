<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <cfinclude template="meta.cfm">
  <cfinclude template="inc.cfm">
  <cfset request.assets.addBootstrapFamms()>
  <cfset request.assets.addAjaxtabs()>
  <cfset request.assets.addAddThis()>
  <cfoutput>#request.assets.renderHead()#</cfoutput>
</head>
<body class="d-flex flex-column min-vh-100">
<cfinclude template="youtube_limit_banner.cfm">
<cfinclude template="header.cfm">

<cfif IsDefined('url.searchvideos')>
  <cfset url.searchvideos = request.sanitize.plain(url.searchvideos, 255)>
  <cfif len(url.searchvideos)>
  <cfinvoke component="#request.cfcpath#.video" method="getSearchTerms" searchKeyWord="#url.searchvideos#" returnvariable="searchedvalue"/>
  <cfif searchedvalue.recordcount>
    <cfinvoke component="#request.cfcpath#.video" method="UpdateSearchTerms" searchKeyWord="#url.searchvideos#"/>
  <cfelse>
    <cfinvoke component="#request.cfcpath#.video" method="insertSearchTerms" searchKeyWord="#url.searchvideos#"/>
  </cfif>
  </cfif>
</cfif>

<section class="vs-hero py-3">
  <div class="container">
    <h1 class="mb-0">Search Results</h1>
    <cfif IsDefined('url.searchvideos') and len(trim(url.searchvideos))>
      <cfoutput><p class="lead mb-0">Videos matching &quot;#encodeForHtml(trim(url.searchvideos))#&quot;</p></cfoutput>
    <cfelse>
      <p class="lead mb-0">Use the search box above to find videos.</p>
    </cfif>
  </div>
</section>

<div class="container flex-grow-1 mb-4">
  <div class="row">
    <aside class="col-lg-3 order-lg-2 mb-4 mb-lg-0">
      <div class="vs-sidebar">
        <div class="card mb-3">
          <div class="card-header">Categories</div>
          <div class="card-body p-0">
            <cfinclude template="categories.cfm">
          </div>
        </div>
        <cfif isDefined('url.ID') AND url.ID NEQ "" AND IsNumeric(url.ID) AND url.ID Neq 0>
        <div class="card mb-3">
          <div class="card-header">Sub Categories</div>
          <div class="card-body p-0">
            <cfinclude template="subcats.cfm">
          </div>
        </div>
        </cfif>
        <div class="card mb-3">
          <div class="card-header">Tags</div>
          <div class="card-body p-0">
            <cfinclude template="tags.cfm">
          </div>
        </div>
        <div class="card mb-3">
          <div class="card-header">Keyword Cloud</div>
          <div class="card-body">
            <cfinclude template="clouds.cfm">
          </div>
        </div>
        <div class="card mb-3">
          <div class="card-header"><cfoutput>#encodeForHtml(request.videoSourceLabel)#</cfoutput></div>
          <div class="card-body p-2">
            <cfinclude template="youtube.cfm">
          </div>
        </div>
      </div>
    </aside>
    <main class="col-lg-9 order-lg-1">
      <div id="vs-main-content">
      <cfif IsDefined('url.searchvideos') and len(trim(url.searchvideos))>
        <cfset tick = GetTickCount()>
        <cfset searched = application.yt.getVideosBySearch(trim(url.searchvideos), "relevance", 1, 50)>
        <cfset tock = GetTickCount()>
        <cfset _searchtime = (tock - tick) / 1000>

        <cfoutput><div class="mb-3"><span class="text-muted small">Search took <strong>#_searchtime#</strong> seconds.</span></div></cfoutput>

        <cfif searched.recordCount>
          <cfset request.pagingBaseLink = "results.cfm?searchvideos=" & encodeForUrl(trim(url.searchvideos)) & "&action=Go">
          <cfinclude template="paging.cfm">
          <cfoutput><p class="text-center small text-muted mb-2">Displaying #pagination.getStartRow()# to #pagination.getMaxRows()# of #searched.total#</p></cfoutput>
          <cfoutput>#pagination.getRenderedHTML()#</cfoutput>
          <div class="row vs-video-grid g-3 mb-4">
            <cfoutput query="searched" startrow="#pagination.getStartRow()#" maxrows="#pagination.getMaxRows()#">
              <div class="col-6 col-md-4 col-lg-3"><cfinclude template="includes/_video_card.cfm"></div>
            </cfoutput>
          </div>
        <cfelse>
          <div class="text-center py-5">
            <img src="images/smilo.png" alt="" class="mb-2 vs-empty-img">
            <cfoutput><p class="text-muted">No videos found for &quot;#encodeForHtml(trim(url.searchvideos))#&quot;. Try different keywords.</p></cfoutput>
          </div>
        </cfif>
      <cfelse>
        <div class="text-center py-5">
          <p class="text-muted">Enter keywords in the search box in the header and click Search to find videos.</p>
          <a href="videos.cfm" class="btn btn-outline-primary">Browse all videos</a>
        </div>
      </cfif>
      </div>
    </main>
  </div>
</div>

<cfinclude template="footer.cfm">
</body>
</html>
