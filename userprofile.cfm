<!--- Get a valid user. --->
<cfdump var="#application.yt.getProfile('#trim(url.code)#')#" label="Result of profile on 'cfjedimaster'">
<!--- Get an invalid user. --->
<cftry>
	<cfset p = application.yt.getProfile("parishiltonlovesbillgates")>
	<cfcatch>
		<cfdump var="#cfcatch#" label="Error from calling invalid profile.">
	</cfcatch>
</cftry>
