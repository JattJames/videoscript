<cfsetting enablecfoutputonly="false">
<cfif structKeyExists(session, "user")>
	<cfset structDelete(session, "user")>
</cfif>
<cflocation url="#request.absoluteURL#index.cfm" addtoken="false" statuscode="302">
