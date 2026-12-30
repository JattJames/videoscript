<cffunction name="stripHTML" access="public" returntype="string" output="false">
	<cfargument name="html" type="string" required="true">
	<cfreturn reReplace(arguments.html, "<[^>]+>", "", "all")>
</cffunction>
