<cfcomponent output="false" hint="Compatibility wrapper: delegates to application.yt (admin.com.yourtube).">
	<cffunction name="init" access="public" returntype="any" output="false">
		<cfreturn this>
	</cffunction>

	<cffunction name="getImpl" access="private" returntype="any" output="false">
		<cfif structKeyExists(application, "yt") AND isObject(application.yt)>
			<cfreturn application.yt>
		</cfif>
		<cfif NOT structKeyExists(variables, "impl") OR NOT isObject(variables.impl)>
			<cfset variables.impl = createObject("component", "admin.com.yourtube").init(
				dsn    = (structKeyExists(application, "dsn")    ? application.dsn    : "videos"),
				dbUser = (structKeyExists(application, "dbUser") ? application.dbUser : "root"),
				dbPass = (structKeyExists(application, "dbPass") ? application.dbPass : "")
			)>
		</cfif>
		<cfreturn variables.impl>
	</cffunction>

	<cffunction name="onMissingMethod" access="public" returntype="any" output="false">
		<cfargument name="missingMethodName" type="string" required="true">
		<cfargument name="missingMethodArguments" type="struct" required="true">
		<cfset var impl = getImpl()>
		<cfif structKeyExists(impl, arguments.missingMethodName)>
			<cfreturn invoke(impl, arguments.missingMethodName, arguments.missingMethodArguments)>
		</cfif>
		<cfthrow message="Unknown method on youtube.cfc" detail="Method '#arguments.missingMethodName#' not found on admin.com.yourtube.">
	</cffunction>
</cfcomponent>
