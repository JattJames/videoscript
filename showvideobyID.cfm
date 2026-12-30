<cfset videoId = "">
<cfif isDefined("url.myid") AND len(trim(url.myid))>
	<cfset videoId = trim(url.myid)>
<cfelseif isDefined("url.myId") AND len(trim(url.myId))>
	<cfset videoId = trim(url.myId)>
<cfelseif isDefined("url.ID") AND len(trim(url.ID))>
	<cfset videoId = trim(url.ID)>
<cfelseif isDefined("url.video") AND len(trim(url.video))>
	<cfset videoId = trim(url.video)>
</cfif>
<cfif structKeyExists(request, "sanitize")>
	<cfset videoId = request.sanitize.videoId(videoId)>
</cfif>
<cfset getDetails = application.yt.getVideo(videoId)>
<cfset videoFound = structKeyExists(getDetails, "ID") AND len(trim(getDetails.ID))>
<cfset commentPageNum = 1>
<cfset commentPageSize = 10>
<cfset commentNextToken = "">
<cfset commentTotal = 0>
<cfset commentVideoId = videoId>
<cfset getComment = queryNew("title,content,author,authorurl,published","varchar,varchar,varchar,varchar,varchar")>
<cfif videoFound>
	<cftry>
		<cfset _commentPage = application.yt.getCommentsPage(structKeyExists(getDetails, "commentsurl") ? getDetails.commentsurl : getDetails.ID, commentPageSize, "")>
		<cfset getComment = _commentPage.comments>
		<cfset commentNextToken = _commentPage.nextPageToken>
		<cfcatch>
			<cflog file="videoscript" type="error" text="showvideobyID comments: #cfcatch.message#">
		</cfcatch>
	</cftry>
	<cfset commentTotal = structKeyExists(getDetails, "numcomments") ? val(getDetails.numcomments) : getComment.recordCount>
</cfif>
<cfset getEmbeddedCode = application.yt.getEmbedCode(videoId)>
<cfinclude template="admin/inc/ActivateURL.cfm">

<cfif videoFound AND structKeyExists(request, "userService")>
	<cftry>
		<cfset _uid = (isDefined("session.user") AND structKeyExists(session.user, "id")) ? session.user.id : "">
		<cfset request.userService.recordVideoView(videoId, _uid)>
		<cfcatch></cfcatch>
	</cftry>
</cfif>
<cfset siteRating = { averageRating = 0, ratingCount = 0, userRating = 0 }>
<cfif videoFound AND structKeyExists(request, "userService")>
	<cfset _uidNum = (isDefined("session.user") AND structKeyExists(session.user, "id")) ? session.user.id : 0>
	<cftry>
		<cfset siteRating = request.userService.getVideoRating(videoId, _uidNum)>
		<cfcatch>
			<cfset siteRating = { averageRating = 0, ratingCount = 0, userRating = 0 }>
		</cfcatch>
	</cftry>
</cfif>

<cfif NOT videoFound>
	<cfoutput>
	<div class="card mb-3">
	  <div class="card-header"><h5 class="mb-0">Video not found</h5></div>
	  <div class="card-body text-center py-5">
	    <img src="images/smilo.png" alt="" class="mb-2 vs-empty-img">
	    <p class="text-muted mb-0">This video is unavailable or the ID is invalid.</p>
	    <a href="videos.cfm" class="btn btn-outline-primary mt-3">Browse videos</a>
	  </div>
	</div>
	</cfoutput>
<cfelse>
<cfset _publishedLabel = request.sanitize.displayDateTime(getDetails.published)>
<cfset _updatedLabel = request.sanitize.displayDateTime(getDetails.updated)>
<cfset _durationLabel = request.sanitize.displayDuration(getDetails.duration, structKeyExists(getDetails, "durationFormatted") ? getDetails.durationFormatted : "")>
<cfoutput>
<div class="card mb-3 vs-watch-card">
  <div class="card-body">
    <div class="vs-watch-kicker">
      <a href="videos.cfm?action=categories&catname=#encodeForUrl(getDetails.categories)#&ID=0">#encodeForHtml(getDetails.categories)#</a>
    </div>
    <h1 class="vs-watch-title">#encodeForHtml(getDetails.title)#</h1>

    <div class="vs-player ratio ratio-16x9 mb-3">
      #getEmbeddedCode#
    </div>

    <div class="vs-watch-meta">
      <div class="vs-watch-stat">
        <span class="vs-watch-stat-label">Duration</span>
        <span class="vs-watch-stat-value">#encodeForHtml(_durationLabel)#</span>
      </div>
      <div class="vs-watch-stat">
        <span class="vs-watch-stat-label">Published</span>
        <span class="vs-watch-stat-value" title="#encodeForHtmlAttribute(getDetails.published)#">#encodeForHtml(_publishedLabel)#</span>
      </div>
      <div class="vs-watch-stat">
        <span class="vs-watch-stat-label">Updated</span>
        <span class="vs-watch-stat-value" title="#encodeForHtmlAttribute(getDetails.updated)#">#encodeForHtml(_updatedLabel)#</span>
      </div>
      <div class="vs-watch-stat">
        <span class="vs-watch-stat-label">Views</span>
        <span class="vs-watch-stat-value">#numberFormat(getDetails.viewcount)#</span>
      </div>
    </div>

    <cfset _avg = siteRating.ratingCount GT 0 ? siteRating.averageRating : (getDetails.averagerating GT 0 ? getDetails.averagerating : 0)>
    <cfset _cnt = siteRating.ratingCount GT 0 ? siteRating.ratingCount : (structKeyExists(getDetails, "numratings") ? getDetails.numratings : 0)>
    <cfset _canRate = isDefined("session.user") AND structKeyExists(session.user, "id") AND siteRating.userRating EQ 0>
    <div class="vs-watch-rating">
      <span class="vs-watch-stat-label">Rating</span>
      <cfif _canRate>
        <form method="post" action="#request.absoluteURL#user/rate_video.cfm" class="vs-rate-form">
          <cfinclude template="includes/_csrf.cfm">
          <input type="hidden" name="video_id" value="#encodeForHtmlAttribute(videoId)#">
          <input type="hidden" name="return_url" value="#encodeForHtmlAttribute(request.absoluteURL & 'videos.cfm?action=show&ID=' & encodeForUrl(videoId))#">
          <span class="vs-rating-hearts" role="group" aria-label="Rate 1 to 5">
            <cfloop from="1" to="5" index="_s">
              <button type="submit" name="rating" value="#_s#" class="vs-heart-btn" aria-label="Rate #_s#" title="Rate #_s#">
                <svg class="vs-heart vs-heart-outline" width="22" height="22" viewBox="0 0 24 24" aria-hidden="true"><path d="M12 21.35l-1.45-1.32C5.4 15.36 2 12.28 2 8.5 2 5.42 4.42 3 7.5 3c1.74 0 3.41.81 4.5 2.09C13.09 3.81 14.76 3 16.5 3 19.58 3 22 5.42 22 8.5c0 3.78-3.4 6.86-8.55 11.54L12 21.35z" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
              </button>
            </cfloop>
          </span>
        </form>
      <cfelse>
        <span class="vs-rating-hearts vs-rating-display" aria-label="Average rating #numberFormat(_avg, "0.0")# out of 5">
          <cfloop from="1" to="5" index="_s">
            <cfset _fill = (_s LTE _avg) ? "full" : (_s - 0.5 LTE _avg ? "half" : "empty")>
            <span class="vs-heart-wrap vs-heart-#_fill#" title="#numberFormat(_avg, "0.0")#">
              <svg class="vs-heart" width="22" height="22" viewBox="0 0 24 24" aria-hidden="true"><path class="vs-heart-stroke" d="M12 21.35l-1.45-1.32C5.4 15.36 2 12.28 2 8.5 2 5.42 4.42 3 7.5 3c1.74 0 3.41.81 4.5 2.09C13.09 3.81 14.76 3 16.5 3 19.58 3 22 5.42 22 8.5c0 3.78-3.4 6.86-8.55 11.54L12 21.35z" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/><path class="vs-heart-fill" d="M12 21.35l-1.45-1.32C5.4 15.36 2 12.28 2 8.5 2 5.42 4.42 3 7.5 3c1.74 0 3.41.81 4.5 2.09C13.09 3.81 14.76 3 16.5 3 19.58 3 22 5.42 22 8.5c0 3.78-3.4 6.86-8.55 11.54L12 21.35z" fill="currentColor"/></svg>
            </span>
          </cfloop>
        </span>
      </cfif>
      <span class="text-muted small">#numberFormat(_cnt)# ratings</span>
      <cfif isDefined("session.user") AND structKeyExists(session.user, "id") AND siteRating.userRating GT 0>
        <span class="text-muted small">(You rated: #siteRating.userRating#)</span>
      </cfif>
    </div>
    <cfif isDefined("url.rated") AND url.rated EQ "1"><div class="alert alert-success py-2 small mb-2">Thanks, your rating was saved.</div></cfif>
    <cfif isDefined("url.already_rated") AND url.already_rated EQ "1"><div class="alert alert-info py-2 small mb-2">You have already rated this video.</div></cfif>
    <cfif isDefined("url.rate_error") AND url.rate_error EQ "1"><div class="alert alert-warning py-2 small mb-2">Could not save rating. Try again.</div></cfif>

    <p class="vs-watch-author mb-3"><span class="vs-watch-stat-label">Author</span> <a href="videos.cfm?action=author&code=#encodeForUrl(ListLast(getDetails.authorurl,'/'))#">#encodeForHtml(getDetails.author)#</a></p>

    <cfif isDefined("session.user") AND structKeyExists(session.user, "id")>
    <div class="vs-watch-actions">
      <div class="vs-watch-action">
        <strong>Save to playlist</strong>
        <cfif isDefined("url.saved") AND url.saved EQ "1"><div class="alert alert-success alert-dismissible py-2 mt-1 mb-0 small" role="alert">Added to playlist.<button type="button" class="btn-close btn-sm" data-bs-dismiss="alert" aria-label="Close"></button></div></cfif>
        <cfif isDefined("url.already") AND url.already EQ "1"><div class="alert alert-info alert-dismissible py-2 mt-1 mb-0 small" role="alert">This video is already in that playlist.<button type="button" class="btn-close btn-sm" data-bs-dismiss="alert" aria-label="Close"></button></div></cfif>
        <cfif isDefined("url.playlist_error") AND url.playlist_error EQ "1"><div class="alert alert-warning alert-dismissible py-2 mt-1 mb-0 small" role="alert">Could not add to playlist. Select a valid playlist and try again.<button type="button" class="btn-close btn-sm" data-bs-dismiss="alert" aria-label="Close"></button></div></cfif>
        <cfset _playlists = request.userService.getPlaylists(session.user.id)>
        <cfif _playlists.recordCount>
        <form method="post" action="#request.absoluteURL#user/save_to_playlist.cfm" class="d-flex flex-wrap align-items-center gap-2 mt-2 needs-validation" novalidate>
          <cfinclude template="includes/_csrf.cfm">
          <input type="hidden" name="video_id" value="#encodeForHtmlAttribute(videoId)#">
          <input type="hidden" name="video_title" value="#encodeForHtmlAttribute(getDetails.title)#">
          <input type="hidden" name="return_url" value="#encodeForHtmlAttribute(request.absoluteURL & 'videos.cfm?action=show&ID=' & encodeForUrl(videoId))#">
          <select name="playlist_id" class="form-select form-select-sm vs-select-sm" required>
            <cfloop query="_playlists"><option value="#_playlists.id#">#encodeForHtml(_playlists.name)#</option></cfloop>
          </select>
          <button type="submit" class="btn btn-sm btn-primary">Add</button>
        </form>
        <cfelse>
        <p class="small text-muted mb-0 mt-1"><a href="#request.absoluteURL#user/playlists.cfm">Create a playlist</a> first, then save videos here.</p>
        </cfif>
      </div>
      <div class="vs-watch-action">
        <strong>Tell a friend</strong>
        <form method="post" action="#request.absoluteURL#user/tell_a_friend.cfm" class="d-flex flex-wrap align-items-center gap-2 mt-2 needs-validation" novalidate>
          <cfinclude template="includes/_csrf.cfm">
          <input type="hidden" name="video_id" value="#encodeForHtmlAttribute(videoId)#">
          <input type="hidden" name="video_title" value="#encodeForHtmlAttribute(getDetails.title)#">
          <input type="hidden" name="return_url" value="#encodeForHtmlAttribute(request.absoluteURL & 'videos.cfm?action=show&ID=' & encodeForUrl(videoId))#">
          <input type="email" name="friend_email" class="form-control form-control-sm vs-email-sm" placeholder="Friend's email" required maxlength="190">
          <button type="submit" class="btn btn-sm btn-outline-primary">Send</button>
        </form>
      </div>
    </div>
    </cfif>

    <div class="vs-watch-description">
      <strong>Description</strong>
      <div class="vs-video-description mt-2">
        <cfif getDetails.content IS "">#ParagraphFormat(ActivateURL(getDetails.description))#
        <cfelseif getDetails.description IS "">#ParagraphFormat(ActivateURL(getDetails.content))#
        <cfelse>No details</cfif>
      </div>
    </div>

    <cfinclude template="includes/_comment_list.cfm">
  </div>
</div>
</cfoutput>
</cfif>
