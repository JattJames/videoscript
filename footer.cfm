<cfset footerText = "Browse and search videos in one place.">
<cfset footerFile = request.absoluteDIR & "\admin\footer\footer.htm">
<cfif FileExists(footerFile)>
	<cffile action="read" file="#footerFile#" variable="footerRaw">
	<cfset footerHtml = footerRaw>
	<cfif findNoCase("<body", footerHtml)>
		<cfset footerHtml = reReplaceNoCase(footerHtml, "(?is).*<body[^>]*>", "")>
		<cfset footerHtml = reReplaceNoCase(footerHtml, "(?is)</body>.*", "")>
	</cfif>
	<cfset footerText = request.sanitize.plain(footerHtml, 0)>
	<cfset footerText = trim(reReplace(footerText, "\s+", " ", "all"))>
</cfif>
<cfif NOT len(footerText)>
	<cfset footerText = "Browse and search videos in one place.">
</cfif>
<footer class="vs-footer">
  <div class="container">
    <div class="row g-4 vs-footer-grid">
      <div class="col-12 col-lg-4">
        <div class="vs-footer-brand">Video Hub</div>
        <p class="vs-footer-lead mb-0">Browse and search <cfoutput>#encodeForHtml(request.videoSourceLabel)#</cfoutput> videos in one place. Top viewed, top rated, and more.</p>
      </div>
      <div class="col-6 col-lg-2">
        <h5>Browse</h5>
        <ul class="list-unstyled vs-footer-links">
          <cfoutput>
          <li><a href="#request.absoluteURL#index.cfm">Home</a></li>
          <li><a href="#request.absoluteURL#videos.cfm?action=toprecentfeatured">Featured</a></li>
          <li><a href="#request.absoluteURL#videos.cfm?action=topviewed">Top Viewed</a></li>
          <li><a href="#request.absoluteURL#videos.cfm?action=toprecent">Recent</a></li>
          <li><a href="#request.absoluteURL#videos.cfm?action=toprated">Top Rated</a></li>
          </cfoutput>
        </ul>
      </div>
      <div class="col-6 col-lg-2">
        <h5>More</h5>
        <ul class="list-unstyled vs-footer-links">
          <cfoutput>
          <li><a href="#request.absoluteURL#videos.cfm?action=advsearch">Advanced Search</a></li>
          <li><a href="#request.absoluteURL#contact.cfm">Contact us</a></li>
          <cfif request.isAdmin><li><a href="#request.absoluteURL#admin/">Admin</a></li></cfif>
          </cfoutput>
        </ul>
      </div>
      <div class="col-12 col-lg-4">
        <h5>About</h5>
        <p class="vs-footer-about mb-0"><cfoutput>#encodeForHtml(footerText)#</cfoutput></p>
      </div>
    </div>
    <div class="vs-copy">
      <cfoutput>&copy; #year(now())# Video Hub. All rights reserved.</cfoutput>
    </div>
  </div>
</footer>
