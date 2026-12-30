<cfcomponent output="false" hint="Input sanitization, CSRF, and safe redirects.">

	<cffunction name="init" access="public" returntype="any" output="false">
		<cfreturn this>
	</cffunction>

	<cffunction name="canonicalizeValue" access="public" returntype="string" output="false">
		<cfargument name="value" type="string" required="false" default="">
		<cfset var s = toString(arguments.value)>
		<cftry>
			<cfset s = canonicalize(s, false, false)>
			<cfcatch>
				<cfset s = toString(arguments.value)>
			</cfcatch>
		</cftry>
		<cfreturn s>
	</cffunction>

	<cffunction name="plain" access="public" returntype="string" output="false">
		<cfargument name="value" type="string" required="false" default="">
		<cfargument name="maxLen" type="numeric" required="false" default="0">
		<cfset var s = canonicalizeValue(arguments.value)>
		<cfset s = reReplace(s, "<[^>]*>", "", "all")>
		<cfset s = replaceList(s, chr(1) & "," & chr(2), "")>
		<cfset s = trim(s)>
		<cfif arguments.maxLen GT 0 AND len(s) GT arguments.maxLen>
			<cfset s = left(s, arguments.maxLen)>
		</cfif>
		<cfreturn s>
	</cffunction>

	<cffunction name="email" access="public" returntype="string" output="false">
		<cfargument name="value" type="string" required="false" default="">
		<cfset var s = lcase(plain(arguments.value, 190))>
		<cfif NOT isValid("email", s)><cfreturn ""></cfif>
		<cfreturn s>
	</cffunction>

	<cffunction name="safeHtml" access="public" returntype="string" output="false">
		<cfargument name="value" type="string" required="false" default="">
		<cfargument name="maxLen" type="numeric" required="false" default="8000">
		<cfset var s = canonicalizeValue(arguments.value)>
		<cftry>
			<cfif NOT isSafeHTML(s)>
				<cfset s = getSafeHTML(s)>
			</cfif>
			<cfcatch>
				<cfset s = plain(s, arguments.maxLen)>
			</cfcatch>
		</cftry>
		<cfset s = reReplaceNoCase(s, "<\s*(script|iframe|object|embed|form|link|meta|style)[^>]*>.*?<\s*/\s*\1\s*>", "", "all")>
		<cfset s = reReplaceNoCase(s, "on[a-z]+\s*=", "", "all")>
		<cfset s = reReplaceNoCase(s, "javascript\s*:", "", "all")>
		<cfif arguments.maxLen GT 0 AND len(s) GT arguments.maxLen>
			<cfset s = left(s, arguments.maxLen)>
		</cfif>
		<cfreturn trim(s)>
	</cffunction>

	<cffunction name="encodeText" access="public" returntype="string" output="false">
		<cfargument name="value" type="string" required="false" default="">
		<cfreturn encodeForHtml(plain(arguments.value))>
	</cffunction>

	<cffunction name="linkifyEncoded" access="public" returntype="string" output="false">
		<cfargument name="value" type="string" required="false" default="">
		<cfset var s = encodeForHtml(canonicalizeValue(arguments.value))>
		<cfset var re = "(https?://[A-Za-z0-9\-\._~:/\?##\[\]@!\$&amp;'\(\)\*\+,;=%]+)">
		<cfset s = reReplaceNoCase(s, re, "<a href=""\1"" target=""_blank"" rel=""noopener noreferrer"">\1</a>", "all")>
		<cfreturn s>
	</cffunction>

	<cffunction name="getCsrfToken" access="public" returntype="string" output="false">
		<cfif NOT structKeyExists(session, "csrfToken") OR NOT len(trim(session.csrfToken))>
			<cfset session.csrfToken = lCase(hash(createUUID() & now() & cgi.remote_addr, "SHA-256"))>
		</cfif>
		<cfreturn session.csrfToken>
	</cffunction>

	<cffunction name="validateCsrf" access="public" returntype="boolean" output="false">
		<cfargument name="token" type="string" required="false" default="">
		<cfset var posted = len(trim(arguments.token)) ? trim(arguments.token) : (structKeyExists(form, "csrf_token") ? trim(form.csrf_token) : "")>
		<cfif NOT structKeyExists(session, "csrfToken")><cfreturn false></cfif>
		<cfif NOT len(posted)><cfreturn false></cfif>
		<cfreturn posted EQ session.csrfToken>
	</cffunction>

	<cffunction name="requireCsrf" access="public" returntype="void" output="false">
		<cfif cgi.request_method EQ "POST" AND NOT validateCsrf()>
			<cfthrow type="InvalidCsrf" message="Invalid request token.">
		</cfif>
	</cffunction>

	<cffunction name="safeReturnUrl" access="public" returntype="string" output="false">
		<cfargument name="urlValue" type="string" required="false" default="">
		<cfargument name="fallback" type="string" required="false" default="">
		<cfset var fallbackUrl = len(trim(arguments.fallback)) ? arguments.fallback : (structKeyExists(request, "absoluteURL") ? request.absoluteURL & "index.cfm" : "index.cfm")>
		<cfset var raw = trim(arguments.urlValue)>
		<cfset var path = "">
		<cfset var base = structKeyExists(request, "absoluteURL") ? request.absoluteURL : "/">
		<cfif NOT len(raw)><cfreturn fallbackUrl></cfif>
		<cfset raw = canonicalizeValue(raw)>
		<cfif findNoCase("javascript:", raw) OR find("\", raw) OR find("//", raw) EQ 1>
			<cfreturn fallbackUrl>
		</cfif>
		<cfif reFindNoCase("^https?://", raw)>
			<cfif NOT (structKeyExists(cgi, "http_host") AND findNoCase(cgi.http_host, raw))>
				<cfreturn fallbackUrl>
			</cfif>
			<cfset path = reReplace(raw, "^https?://[^/]+", "")>
		<cfelse>
			<cfset path = raw>
		</cfif>
		<cfif left(path, 1) NEQ "/">
			<cfif left(path, len(base)) EQ base>
				<cfreturn path>
			</cfif>
			<cfset path = base & path>
		</cfif>
		<cfif left(path, len(base)) NEQ base AND left(path, 1) EQ "/">
			<!--- allow same-app absolute path under /videoscript-master/ --->
			<cfif find("/videoscript-master/", path) NEQ 1 AND path NEQ "/videoscript-master">
				<cfif left(base, 1) EQ "/" AND find(base, path) NEQ 1>
					<cfreturn fallbackUrl>
				</cfif>
			</cfif>
		</cfif>
		<cfif find("..", path)><cfreturn fallbackUrl></cfif>
		<cfreturn path>
	</cffunction>

	<cffunction name="videoId" access="public" returntype="string" output="false">
		<cfargument name="value" type="string" required="false" default="">
		<cfset var s = plain(arguments.value, 100)>
		<cfif reFind("^[A-Za-z0-9_\-:]+$", s)><cfreturn s></cfif>
		<cfreturn "">
	</cffunction>

	<cffunction name="isoDate" access="public" returntype="string" output="false">
		<cfargument name="value" type="string" required="false" default="">
		<cfset var s = plain(arguments.value, 10)>
		<cfif NOT len(s) OR NOT isDate(s)><cfreturn ""></cfif>
		<cfreturn dateFormat(s, "yyyy-mm-dd")>
	</cffunction>

	<cffunction name="displayDateTime" access="public" returntype="string" output="false" hint="Formats ISO timestamps such as 2026-12-29T17:52:01Z for display.">
		<cfargument name="value" type="string" required="false" default="">
		<cfset var raw = plain(arguments.value, 40)>
		<cfset var normalized = "">
		<cfset var parsed = "">
		<cfif NOT len(raw)><cfreturn ""></cfif>
		<cfset normalized = replace(raw, "T", " ", "all")>
		<cfif right(normalized, 1) EQ "Z">
			<cfset normalized = left(normalized, len(normalized) - 1)>
		</cfif>
		<cfset normalized = reReplace(normalized, "\.\d+$", "")>
		<cftry>
			<cfif isDate(normalized)>
				<cfset parsed = parseDateTime(normalized)>
				<cfreturn dateFormat(parsed, "mmm d, yyyy") & ", " & timeFormat(parsed, "h:mm tt")>
			</cfif>
			<cfcatch></cfcatch>
		</cftry>
		<cfreturn raw>
	</cffunction>

	<cffunction name="displayDuration" access="public" returntype="string" output="false" hint="Shows a clock duration. Numeric values are treated as seconds.">
		<cfargument name="value" type="string" required="false" default="">
		<cfargument name="formatted" type="string" required="false" default="">
		<cfset var pretty = plain(arguments.formatted, 20)>
		<cfset var raw = plain(arguments.value, 20)>
		<cfset var seconds = 0>
		<cfset var hours = 0>
		<cfset var minutes = 0>
		<cfset var remain = 0>
		<cfif len(pretty) AND find(":", pretty)><cfreturn pretty></cfif>
		<cfif len(raw) AND find(":", raw)><cfreturn raw></cfif>
		<cfif NOT isNumeric(raw)><cfreturn raw></cfif>
		<cfset seconds = int(val(raw))>
		<cfif seconds LT 0><cfset seconds = 0></cfif>
		<cfset hours = int(seconds / 3600)>
		<cfset minutes = int((seconds mod 3600) / 60)>
		<cfset remain = seconds mod 60>
		<cfif hours GT 0>
			<cfreturn hours & ":" & numberFormat(minutes, "09") & ":" & numberFormat(remain, "09")>
		</cfif>
		<cfreturn minutes & ":" & numberFormat(remain, "09")>
	</cffunction>

	<cffunction name="pageToken" access="public" returntype="string" output="false">
		<cfargument name="value" type="string" required="false" default="">
		<cfset var s = plain(arguments.value, 0)>
		<cfif len(s) GT 1024><cfreturn ""></cfif>
		<cfif reFind("^[A-Za-z0-9_\-=+\/]+$", s)><cfreturn s></cfif>
		<cfreturn "">
	</cffunction>

	<cffunction name="orderedDates" access="public" returntype="struct" output="false">
		<cfargument name="afterValue" type="string" required="false" default="">
		<cfargument name="beforeValue" type="string" required="false" default="">
		<cfset var afterDate = isoDate(arguments.afterValue)>
		<cfset var beforeDate = isoDate(arguments.beforeValue)>
		<cfset var tmp = "">
		<cfif len(afterDate) AND len(beforeDate) AND dateCompare(afterDate, beforeDate) GT 0>
			<cfset tmp = afterDate>
			<cfset afterDate = beforeDate>
			<cfset beforeDate = tmp>
		</cfif>
		<cfreturn { after=afterDate, before=beforeDate }>
	</cffunction>

</cfcomponent>
