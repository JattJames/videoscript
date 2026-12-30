<cfcomponent output="false" hint="Simple query pagination helper used by templates.">
	<cfset variables.q = "">
	<cfset variables.baseLink = "">
	<cfset variables.itemsPerPage = 12>
	<cfset variables.showNumericLinks = true>

	<cffunction name="init" access="public" returntype="any" output="false">
		<cfreturn this>
	</cffunction>

	<cffunction name="setQueryToPaginate" access="public" returntype="void" output="false">
		<cfargument name="q" type="query" required="true">
		<cfset variables.q = arguments.q>
	</cffunction>

	<cffunction name="setBaseLink" access="public" returntype="void" output="false">
		<cfargument name="link" type="string" required="true">
		<cfset variables.baseLink = arguments.link>
	</cffunction>

	<cffunction name="setItemsPerPage" access="public" returntype="void" output="false">
		<cfargument name="n" type="numeric" required="true">
		<cfset variables.itemsPerPage = max(1, val(arguments.n))>
	</cffunction>

	<cffunction name="setShowNumericLinks" access="public" returntype="void" output="false">
		<cfargument name="b" type="boolean" required="true">
		<cfset variables.showNumericLinks = arguments.b>
	</cffunction>

	<cffunction name="getTotalNumberOfPages" access="public" returntype="numeric" output="false">
		<cfif NOT isQuery(variables.q)>
			<cfreturn 0>
		</cfif>
		<cfreturn ceiling(variables.q.recordCount / variables.itemsPerPage)>
	</cffunction>

	<cffunction name="getStartRow" access="public" returntype="numeric" output="false">
		<cfset var s = 1>
		<cfif isDefined("url.start") AND isNumeric(url.start) AND val(url.start) GTE 1>
			<cfset s = val(url.start)>
		</cfif>
		<cfreturn s>
	</cffunction>

	<cffunction name="getMaxRows" access="public" returntype="numeric" output="false">
		<cfreturn variables.itemsPerPage>
	</cffunction>

	<cffunction name="getRenderedHTML" access="public" returntype="string" output="false">
		<cfset var totalPages = getTotalNumberOfPages()>
		<cfset var startRow = getStartRow()>
		<cfset var currentPage = ceiling(startRow / variables.itemsPerPage)>
		<cfset var html = "">
		<cfset var joinChar = "">
		<cfset var i = 0>
		<cfset var targetStart = 1>
		<cfset var pageUrl = "">
		<cfset var low = 1>
		<cfset var high = 1>

		<cfif totalPages LTE 1>
			<cfreturn "">
		</cfif>

		<cfif NOT len(trim(variables.baseLink))>
			<cfset variables.baseLink = cgi.script_name>
		</cfif>

		<cfset joinChar = (find("?", variables.baseLink) ? "&" : "?")>

		<!--- Bootstrap 5 pagination + js-ajax-pagination for AJAX --->
		<cfset html = '<nav class="js-ajax-pagination vs-pagination-wrapper" aria-label="Page navigation"><ul class="pagination pagination-lg justify-content-center flex-wrap mb-0">'>

		<!--- Prev --->
		<cfif currentPage GT 1>
			<cfset targetStart = ((currentPage-2) * variables.itemsPerPage) + 1>
			<cfset pageUrl = encodeForHtmlAttribute(variables.baseLink & joinChar & "start=" & targetStart)>
			<cfset html &= '<li class="page-item"><a class="page-link" href="' & pageUrl & '">&laquo; Prev</a></li>'>
		<cfelse>
			<cfset html &= '<li class="page-item disabled"><span class="page-link">&laquo; Prev</span></li>'>
		</cfif>

		<!--- Numeric: show window around current (e.g. 1 ... 4 5 6 ... 12) --->
		<cfif variables.showNumericLinks>
			<cfset low = max(1, currentPage - 2)>
			<cfset high = min(totalPages, currentPage + 2)>
			<cfif low GT 1>
				<cfset targetStart = 1>
				<cfset pageUrl = encodeForHtmlAttribute(variables.baseLink & joinChar & "start=" & targetStart)>
				<cfset html &= '<li class="page-item"><a class="page-link" href="' & pageUrl & '">1</a></li>'>
				<cfif low GT 2>
					<cfset html &= '<li class="page-item disabled"><span class="page-link">&hellip;</span></li>'>
				</cfif>
			</cfif>
			<cfloop from="#low#" to="#high#" index="i">
				<cfset targetStart = ((i-1) * variables.itemsPerPage) + 1>
				<cfif i EQ currentPage>
					<cfset html &= '<li class="page-item active" aria-current="page"><span class="page-link">' & i & '</span></li>'>
				<cfelse>
					<cfset pageUrl = encodeForHtmlAttribute(variables.baseLink & joinChar & "start=" & targetStart)>
					<cfset html &= '<li class="page-item"><a class="page-link" href="' & pageUrl & '">' & i & '</a></li>'>
				</cfif>
			</cfloop>
			<cfif high LT totalPages>
				<cfif high LT totalPages - 1>
					<cfset html &= '<li class="page-item disabled"><span class="page-link">&hellip;</span></li>'>
				</cfif>
				<cfset targetStart = ((totalPages-1) * variables.itemsPerPage) + 1>
				<cfset pageUrl = encodeForHtmlAttribute(variables.baseLink & joinChar & "start=" & targetStart)>
				<cfset html &= '<li class="page-item"><a class="page-link" href="' & pageUrl & '">' & totalPages & '</a></li>'>
			</cfif>
		</cfif>

		<!--- Next --->
		<cfif currentPage LT totalPages>
			<cfset targetStart = (currentPage * variables.itemsPerPage) + 1>
			<cfset pageUrl = encodeForHtmlAttribute(variables.baseLink & joinChar & "start=" & targetStart)>
			<cfset html &= '<li class="page-item"><a class="page-link" href="' & pageUrl & '">Next &raquo;</a></li>'>
		<cfelse>
			<cfset html &= '<li class="page-item disabled"><span class="page-link">Next &raquo;</span></li>'>
		</cfif>

		<cfset html &= "</ul></nav>">
		<cfreturn html>
	</cffunction>
</cfcomponent>
