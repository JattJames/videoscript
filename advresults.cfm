<cfparam name="url.select_lang" default="0">
<cfparam name="url.racedcondition" default="False">
<cfparam name="url.timeconstraint" default="all_time">
<cfparam name="url.author" default="">
<cfparam name="url.orderby" default="relevance">
<cfparam name="url.published_after" default="">
<cfparam name="url.published_before" default="">

<cfset _searchtime = 0>
<cfset searchError = "">
<cfset searched = queryNew("ID,title,thumbnail_url,thumbnail_width,thumbnail_height,author,authorurl,averagerating,numratings,viewcount,duration,categories,commentsurl,keywords,published,updated,description,content,numcomments,total","varchar,varchar,varchar,integer,integer,varchar,varchar,decimal,integer,varchar,integer,varchar,varchar,varchar,varchar,varchar,varchar,varchar,integer,integer")>
<cfset queryAddRow(searched, 1)>
<cfset querySetCell(searched, "total", 0, 1)>
<cfset _dates = request.sanitize.orderedDates(url.published_after, url.published_before)>
<cfset url.published_after = _dates.after>
<cfset url.published_before = _dates.before>

<cfif isDefined('url.searchstring') and len(trim(url.searchstring))>
  <cfset _orderBy = isDefined('url.orderby') and len(trim(url.orderby)) ? trim(url.orderby) : "relevance">
  <cfset _orderBy = lcase(reReplace(_orderBy, "viewcount", "viewCount"))>
  <cfset _lang = isDefined('url.select_lang') ? trim(url.select_lang) : "0">
  <cfset _author = isDefined('url.author') ? trim(url.author) : "">
  <cfset _time = isDefined('url.timeconstraint') ? trim(url.timeconstraint) : "all_time">
  <cfset _after = url.published_after>
  <cfset _before = url.published_before>
  <cfset url.searchstring = request.sanitize.plain(url.searchstring, 255)>
  <cfset tick = GetTickCount()>

  <cftry>
    <cfif _lang EQ 0 AND _author EQ "">
      <cfset searched = application.yt.getVideosBySearch(search=trim(url.searchstring), sort=_orderBy, startIndex=1, maxResults=50, time=_time, publishedAfter=_after, publishedBefore=_before)>
    <cfelseif _lang NEQ 0 AND _author NEQ "">
      <cfset searched = application.yt.getVideosBySearch(search=trim(url.searchstring), sort=_orderBy, startIndex=1, maxResults=50, lang=_lang, author=_author, time=_time, publishedAfter=_after, publishedBefore=_before)>
    <cfelseif _lang NEQ 0 AND _author EQ "">
      <cfset searched = application.yt.getVideosBySearch(search=trim(url.searchstring), sort=_orderBy, startIndex=1, maxResults=50, lang=_lang, time=_time, publishedAfter=_after, publishedBefore=_before)>
    <cfelse>
      <cfset searched = application.yt.getVideosBySearch(search=trim(url.searchstring), sort=_orderBy, startIndex=1, maxResults=50, author=_author, time=_time, publishedAfter=_after, publishedBefore=_before)>
    </cfif>
    <cfcatch>
      <cflog file="VideoManagement" type="error" text="advresults search failed: #cfcatch.message# #cfcatch.detail#">
      <cfset searchError = "Search could not be completed. Try different filters or keywords.">
      <cfset searched = queryNew("ID,title,thumbnail_url,thumbnail_width,thumbnail_height,author,authorurl,averagerating,numratings,viewcount,duration,categories,commentsurl,keywords,published,updated,description,content,numcomments,total","varchar,varchar,varchar,integer,integer,varchar,varchar,decimal,integer,varchar,integer,varchar,varchar,varchar,varchar,varchar,varchar,varchar,integer,integer")>
      <cfset queryAddRow(searched, 1)>
      <cfset querySetCell(searched, "total", 0, 1)>
    </cfcatch>
  </cftry>

  <cfset tock = GetTickCount()>
  <cfset _searchtime = (tock - tick) / 1000>
</cfif>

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

<section class="vs-hero py-3">
  <div class="container">
    <h1 class="mb-0">Advanced search results</h1>
    <cfif isDefined('url.searchstring') and len(trim(url.searchstring))>
      <cfoutput><p class="lead mb-0">Results for &quot;#encodeForHtml(trim(url.searchstring))#&quot;</p></cfoutput>
    <cfelse>
      <cfoutput><p class="lead mb-0">Use <a href="#request.absoluteURL#videos.cfm?action=advsearch">Advanced search</a> to filter by keyword, language, time, and author.</p></cfoutput>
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
        <div class="card mb-3">
          <div class="card-header">Tags</div>
          <div class="card-body p-0">
            <cfinclude template="tags.cfm">
          </div>
        </div>
        <div class="card mb-3">
          <div class="card-header">Keyword cloud</div>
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
      <cfif isDefined('url.searchstring') and len(trim(url.searchstring))>
        <cfoutput><div class="mb-3"><span class="text-muted small">Search took <strong>#_searchtime#</strong> seconds.</span></div></cfoutput>
        <cfif len(searchError)>
          <div class="alert alert-warning"><cfoutput>#encodeForHtml(searchError)#</cfoutput></div>
        </cfif>

        <cfif searched.recordCount and searched.total GT 0>
          <cfset request.pagingBaseLink = "advresults.cfm?searchstring=" & encodeForUrl(trim(url.searchstring)) & "&select_lang=" & encodeForUrl(url.select_lang) & "&racedcondition=" & encodeForUrl(url.racedcondition) & "&timeconstraint=" & encodeForUrl(url.timeconstraint) & "&author=" & encodeForUrl(url.author) & "&orderby=" & encodeForUrl(url.orderby) & "&published_after=" & encodeForUrl(url.published_after) & "&published_before=" & encodeForUrl(url.published_before) & "&sbtSearch=Search+Videos">
          <cfinclude template="paging.cfm">
          <cfoutput><p class="text-center small text-muted mb-2">Displaying #pagination.getStartRow()# to #pagination.getMaxRows()# of #searched.total#</p></cfoutput>
          <cfoutput>#pagination.getRenderedHTML()#</cfoutput>
          <div class="row vs-video-grid g-3 mb-4">
            <cfoutput query="searched" startrow="#pagination.getStartRow()#" maxrows="#pagination.getMaxRows()#">
              <div class="col-6 col-md-4 col-lg-3"><cfinclude template="includes/_video_card.cfm"></div>
            </cfoutput>
          </div>
        <cfelseif NOT len(searchError)>
          <div class="text-center py-5">
            <img src="images/smilo.png" alt="" class="mb-2 vs-empty-img">
            <cfoutput><p class="text-muted">No videos found for &quot;#encodeForHtml(trim(url.searchstring))#&quot;. Try different filters or keywords.</p></cfoutput>
            <a href="videos.cfm?action=advsearch" class="btn btn-outline-primary">Advanced search</a>
          </div>
        </cfif>
      <cfelse>
        <div class="text-center py-5">
          <p class="text-muted">Submit a search from the Advanced search page.</p>
          <a href="videos.cfm?action=advsearch" class="btn btn-outline-primary">Advanced search</a>
        </div>
      </cfif>
      </div>
    </main>
  </div>
</div>

<cfinclude template="footer.cfm">
</body>
</html>
