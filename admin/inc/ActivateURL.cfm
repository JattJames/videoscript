<cffunction name="ActivateURL" access="public" returntype="string" output="false">
	<cfargument name="text" type="string" required="true">
	<cfif structKeyExists(request, "sanitize")>
		<cfreturn request.sanitize.linkifyEncoded(arguments.text)>
	</cfif>
	<cfreturn encodeForHtml(arguments.text)>
</cffunction>
