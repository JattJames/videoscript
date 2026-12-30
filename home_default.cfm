<cfset homeVideos = application.yt.getRecentlyFeaturedVideos(1, 24)>
<cfoutput>
<div class="mb-3">
  <h2 class="h5 mb-0">Popular &amp; trending</h2>
  <p class="text-muted small mb-0">Most popular videos right now</p>
</div>

<cfif homeVideos.recordCount>
  <div class="row vs-video-grid g-3 mb-4">
    <cfloop query="homeVideos">
      <div class="col-6 col-md-4 col-lg-3"><cfinclude template="includes/_video_card.cfm"></div>
    </cfloop>
  </div>
  <p class="text-center">
    <a href="#request.absoluteURL#videos.cfm?action=toprecentfeatured" class="btn btn-outline-primary">View all featured</a>
    <a href="#request.absoluteURL#videos.cfm?action=toprecent" class="btn btn-outline-secondary ms-2">Browse recent</a>
  </p>
<cfelse>
  <cftry>
    <cfset fallbackVideos = application.yt.getVideosBySearch("music", "viewCount", 1, 12)>
    <cfif fallbackVideos.recordCount>
      <div class="row vs-video-grid g-3 mb-4">
        <cfloop query="fallbackVideos">
          <div class="col-6 col-md-4 col-lg-3"><cfinclude template="includes/_video_card.cfm"></div>
        </cfloop>
      </div>
      <p class="text-center">
        <a href="#request.absoluteURL#videos.cfm?action=toprecent" class="btn btn-outline-primary">Browse recent</a>
      </p>
    <cfelse>
      <div class="text-center py-5 bg-light rounded">
        <p class="text-muted mb-2">No videos available yet.</p>
        <a href="#request.absoluteURL#videos.cfm?action=toprecent" class="btn btn-primary">Browse recent</a>
      </div>
    </cfif>
    <cfcatch>
      <div class="text-center py-5 bg-light rounded">
        <p class="text-muted mb-2">Videos will appear here once the API is configured.</p>
        <a href="#request.absoluteURL#videos.cfm?action=toprecent" class="btn btn-primary">Browse recent</a>
      </div>
    </cfcatch>
  </cftry>
</cfif>
</cfoutput>
