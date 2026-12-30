<cfif structKeyExists(request, "sanitize")>
<cfoutput><input type="hidden" name="csrf_token" value="#encodeForHtmlAttribute(request.sanitize.getCsrfToken())#"></cfoutput>
</cfif>
