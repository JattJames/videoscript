<cfsetting enablecfoutputonly="false">
<cfif NOT request.isLoggedIn>
	<cflocation url="#request.absoluteURL#auth/login.cfm" addtoken="false" statuscode="302">
</cfif>
<cfparam name="form.playlist_id" default="0">
<cfparam name="form.video_id" default="">
<cfparam name="form.video_title" default="">
<cfparam name="form.return_url" default="">
<cfset _playlistId = val(form.playlist_id)>
<cfset _videoId = request.sanitize.videoId(form.video_id)>
<cfset _title = request.sanitize.plain(form.video_title, 500)>
<cfset _url = request.sanitize.safeReturnUrl(form.return_url, request.absoluteURL & "index.cfm")>
<cfif NOT request.sanitize.validateCsrf()>
	<cfset _url = _url & (find("?", _url) ? "&" : "?") & "playlist_error=1">
	<cflocation url="#_url#" addtoken="false" statuscode="302">
</cfif>
<cfif _playlistId GT 0 AND len(_videoId)>
	<cftry>
		<cfset addResult = request.userService.addToPlaylist(_playlistId, session.user.id, _videoId, _title)>
		<cfif addResult.success>
			<cfset _url = _url & (find("?", _url) ? "&" : "?") & (addResult.added ? "saved=1" : "already=1")>
		<cfelse>
			<cfset _url = _url & (find("?", _url) ? "&" : "?") & "playlist_error=1">
		</cfif>
		<cfcatch>
			<cfset _url = _url & (find("?", _url) ? "&" : "?") & "playlist_error=1">
		</cfcatch>
	</cftry>
<cfelse>
	<cfset _url = _url & (find("?", _url) ? "&" : "?") & "playlist_error=1">
</cfif>
<cflocation url="#_url#" addtoken="false" statuscode="302">
