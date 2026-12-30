<cfif NOT request.youtubeApiConfigured>
<cfoutput>
<div id="youtube-api-overlay" class="vs-overlay position-fixed top-0 start-0 w-100 h-100 d-flex align-items-center justify-content-center">
  <div class="card vs-overlay-card shadow-lg p-4 mx-3">
    <h2 class="h4 mb-3">#encodeForHtml(request.videoSourceLabel)# API not found</h2>
    <p class="text-muted mb-4">Add credentials for the active video source to enable browsing and search.</p>
    <div class="d-flex flex-column flex-sm-row gap-2">
      <a href="#request.absoluteURL#admin/video-api.cfm" class="btn btn-primary">Open Admin and add API</a>
    </div>
  </div>
</div>
</cfoutput>
</cfif>
