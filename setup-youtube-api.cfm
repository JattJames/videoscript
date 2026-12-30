<cfif NOT request.isAdmin>
	<cflocation url="#request.absoluteURL#auth/login.cfm" addtoken="false" statuscode="302">
</cfif>
<cflocation url="#request.absoluteURL#admin/video-api.cfm" addtoken="false" statuscode="302">
