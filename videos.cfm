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
<cfinclude template="youtube_api_overlay.cfm">
<cfinclude template="youtube_limit_banner.cfm">
<cfinclude template="header.cfm">
<cfinclude template="progress_bar.cfm">
<section class="vs-hero py-4">
  <div class="container">
    <div class="row align-items-center">
      <div class="col-lg-8">
        <h1>Watch &amp; Discover Videos</h1>
        <p class="lead mb-0">Browse top viewed, top rated, and trending videos from <cfoutput>#encodeForHtml(request.videoSourceLabel)#</cfoutput>.</p>
      </div>
      <div class="col-lg-4 mt-3 mt-lg-0 text-lg-end">
        <cfoutput><a href="#request.absoluteURL#videos.cfm?action=toprecent" class="btn btn-light btn-lg">Browse Recent</a></cfoutput>
      </div>
    </div>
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
          <div class="card-header">Sub Categories</div>
          <div class="card-body p-0">
            <cfinclude template="subcats.cfm">
          </div>
        </div>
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
        <cfinclude template="includes/_month_calendar.cfm">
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
      <cfif isDefined('url.action') and url.action eq 'show'>
      <div class="row g-3">
        <div class="col-12">
          <cfinclude template="manage.cfm">
        </div>
        <div class="col-12">
          <div class="card mb-3 vs-watch-options">
            <div class="card-header">Video Options</div>
            <div class="card-body">
              <div class="row g-3">
                <div class="col-md-4">
                  <p class="small mb-2"><strong>Share</strong></p>
                  <cfoutput>
                  <button type="button" class="btn btn-outline-primary btn-sm me-1 vs-share-btn" data-url="#request.absoluteURL#videos.cfm?action=show&ID=#encodeForHtmlAttribute(request.sanitize.videoId(url.ID))#" data-title="#encodeForHtmlAttribute(getDetails.title)#" title="Share this video">Share</button>
                  <a href="mailto:?subject=#encodeForUrl(getDetails.title)#&amp;body=#encodeForUrl(request.absoluteURL & 'videos.cfm?action=show&ID=' & request.sanitize.videoId(url.ID))#" class="btn btn-outline-secondary btn-sm" title="Email link">Email</a>
                  </cfoutput>
                </div>
                <div class="col-md-5">
                  <p class="small mb-1"><strong>Embed</strong></p>
                  <cfoutput><textarea class="form-control form-control-sm" rows="3" readonly>#encodeForHtml(trim(getEmbeddedCode))#</textarea></cfoutput>
                </div>
                <div class="col-md-3">
                  <p class="small mb-1"><strong>Keywords</strong></p>
                  <cfif structKeyExists(getDetails, "keywords") AND len(trim(getDetails.keywords))>
                    <cfoutput><p class="small mb-0">#encodeForHtml(getDetails.keywords)#</p></cfoutput>
                  <cfelse>
                    <p class="text-muted small mb-0">No keywords found.</p>
                  </cfif>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
      <cfelse>
      <cfinclude template="manage.cfm">
      </cfif>
      </div>
    </main>
  </div>
</div>

<cfinclude template="footer.cfm">
</body>
</html>
