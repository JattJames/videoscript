<cfsetting enablecfoutputonly="false">
<cfif NOT request.isLoggedIn>
	<cflocation url="#request.absoluteURL#auth/login.cfm" addtoken="false" statuscode="302">
</cfif>
<cfparam name="form.video_id" default="">
<cfparam name="form.rating" default="0">
<cfparam name="form.return_url" default="">
<cfset _url = request.sanitize.safeReturnUrl(form.return_url, request.absoluteURL & "index.cfm")>
<cfif NOT request.sanitize.validateCsrf()>
	<cfset _url = _url & (find("?", _url) ? "&" : "?") & "rate_error=1">
	<cflocation url="#_url#" addtoken="false" statuscode="302">
</cfif>
<cfset local.vid = request.sanitize.videoId(form.video_id)>
<cfif len(local.vid) AND val(form.rating) GTE 1 AND val(form.rating) LTE 5>
	<cfset rateResult = request.userService.submitVideoRating(local.vid, session.user.id, val(form.rating))>
	<cfif rateResult.success>
		<cfset _url = _url & (find("?", _url) ? "&" : "?") & "rated=1">
	<cfelseif rateResult.alreadyRated>
		<cfset _url = _url & (find("?", _url) ? "&" : "?") & "already_rated=1">
	<cfelse>
		<cfset _url = _url & (find("?", _url) ? "&" : "?") & "rate_error=1">
	</cfif>
<cfelse>
	<cfset _url = _url & (find("?", _url) ? "&" : "?") & "rate_error=1">
</cfif>
<cflocation url="#_url#" addtoken="false" statuscode="302">
