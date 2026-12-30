<cfsetting enablecfoutputonly="false">
<cfif NOT request.isLoggedIn>
	<cflocation url="#request.absoluteURL#auth/login.cfm" addtoken="false" statuscode="302">
</cfif>
<cfparam name="form.friend_email" default="">
<cfparam name="form.video_id" default="">
<cfparam name="form.video_title" default="">
<cfparam name="form.return_url" default="#request.absoluteURL#index.cfm">
<cfset _url = request.sanitize.safeReturnUrl(form.return_url, request.absoluteURL & "index.cfm")>
<cfif NOT request.sanitize.validateCsrf()>
	<cflocation url="#_url#" addtoken="false" statuscode="302">
</cfif>
<cfset _uid = session.user.id>
<cfset _senderName = len(session.user.display_name) ? session.user.display_name : "A friend">
<cfset local.vid = request.sanitize.videoId(form.video_id)>
<cfset local.emailAddr = request.sanitize.email(form.friend_email)>
<cfset local.title = request.sanitize.plain(form.video_title, 200)>
<cfset _videoUrl = request.absoluteURL & "videos.cfm?action=show&ID=" & encodeForUrl(local.vid)>
<cfset nativeId = application.yt.nativeId(local.vid)>
<cfset _videoThumb = "">
<cfif request.videoSource EQ "youtube">
	<cfset _videoThumb = "https://img.youtube.com/vi/" & encodeForUrl(nativeId) & "/mqdefault.jpg">
<cfelse>
	<cftry>
		<cfset thumb = application.yt.getThumbnail(local.vid)>
		<cfif structKeyExists(thumb, "thumb2")><cfset _videoThumb = thumb.thumb2></cfif>
		<cfcatch></cfcatch>
	</cftry>
</cfif>
<cfif len(local.emailAddr) AND len(local.vid)>
	<cfset request.userService.logTellAFriend(_uid, local.vid, local.emailAddr)>
	<cf_email to="#local.emailAddr#" from="#request.w#" subject="A friend shared a video with you" template="video_share" videoTitle="#encodeForHtml(len(local.title) ? local.title : local.vid)#" videoUrl="#_videoUrl#" videoThumbUrl="#_videoThumb#" senderName="#encodeForHtml(_senderName)#" siteName="Video Hub" siteUrl="#request.absoluteURL#" donotsend="false">
</cfif>
<cfset _url = _url & (find("?", _url) ? "&" : "?") & "sent=1">
<cflocation url="#_url#" addtoken="false" statuscode="302">
