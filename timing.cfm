<cfoutput>
<cfset theDate = now()>
<cfset pubDate = theDate>
<cfif isDefined("published") AND len(trim(published))>
	<cftry>
		<cfset pubDate = parseDateTime(published)>
		<cfcatch><cfset pubDate = theDate></cfcatch>
	</cftry>
<cfelse>
	<cfset pubDate = theDate>
</cfif>
<cfset yrs = datediff("yyyy",pubDate,theDate)>
<cfset mons = datediff("m",pubDate,theDate) mod 12>

<cfif val(yrs)>
  <cfif yrs eq 1>
    One year
    <cfelse>
    #yrs# years
  </cfif>
  <cfif mons eq 1>
    one month ago
    <cfelseif val(mons)>
    #mons# months
  </cfif>
  <cfelseif val(mons)>
  <cfif mons eq 1>
    One month ago
    <cfelse>
    #mons# months
  </cfif>
  <cfelse>
  <cfset days = datediff("d",pubDate,theDate) mod 31>
  <cfif days eq 0>
    <cfset hrs  = datediff("h",pubDate,theDate) mod 24>
    <cfif val(hrs) eq 1>
      One hour ago
      <cfelseif val(hrs)>
      #hrs# hours ago
      <cfelse>
      <cfset mins = datediff("n",pubDate,theDate)>
      #mins# minutes ago
    </cfif>
    <cfelseif days eq 1>
    Yesterday
    <cfelse>
    #days# days ago
  </cfif>
</cfif>
</cfoutput>