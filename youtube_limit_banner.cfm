<cfif isDefined("request.youtubeLimitExceeded") AND request.youtubeLimitExceeded>
<cfset _adminURL = request.absoluteURL & "admin/video-api.cfm">
<cfoutput>
<div class="vs-limit-banner youtube-limit-banner">
	<strong>You have exceeded your #encodeForHtml(request.videoSourceLabel)# API limit.</strong> You won't be able to see more videos until the limit resets or you update your key.
	<a href="#_adminURL#">Update your API key in Admin</a> and reload the site to continue.
</div>
</cfoutput>
</cfif>
