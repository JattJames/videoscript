<cfparam name="videoLinkAction" default="show">
<cfset _link = "videos.cfm?action=" & videoLinkAction & "&ID=" & ID>
<cfset _rating = val(averagerating)>
<cfoutput>
<div class="card h-100">
  <a href="#_link#" class="text-decoration-none vs-card-title-link">
    <img src="#encodeForHtmlAttribute(thumbnail_url)#" class="card-img-top" alt="#encodeForHtmlAttribute(left(title,80))#" loading="lazy" width="320" height="180" data-fallback="1" data-fallback-src="images/fon02.png">
  </a>
  <div class="card-body">
    <h6 class="card-title"><a href="#_link#" class="text-decoration-none vs-card-title-link">#encodeForHtml(left(title, 60))#<cfif len(title) GT 60>...</cfif></a></h6>
    <div class="vs-meta">
      <cfinclude template="../timing.cfm">
    </div>
    <div class="vs-stars" aria-label="Rating #numberFormat(_rating, '0.0')# out of 5">
      <cfloop from="1" to="5" index="_s">
        <cfset _fill = "empty">
        <cfif _s LTE _rating>
          <cfset _fill = "full">
        <cfelseif (_s - 0.5) LTE _rating>
          <cfset _fill = "half">
        </cfif>
        <span class="vs-star vs-star-#_fill#">
          <svg class="vs-star-svg vs-star-base" viewBox="0 0 24 24" aria-hidden="true"><path d="M12 2.6l2.7 5.5 6.1.9-4.4 4.3 1 6.1L12 16.8 6.6 19.4l1-6.1L3.2 9l6.1-.9L12 2.6z"/></svg>
          <cfif _fill EQ "half">
            <span class="vs-star-half-fill"><svg class="vs-star-svg" viewBox="0 0 24 24" aria-hidden="true"><path d="M12 2.6l2.7 5.5 6.1.9-4.4 4.3 1 6.1L12 16.8 6.6 19.4l1-6.1L3.2 9l6.1-.9L12 2.6z"/></svg></span>
          </cfif>
        </span>
      </cfloop>
    </div>
    <p class="card-text mb-0">
      <cfif viewcount IS "">0<cfelse>#numberFormat(viewcount)#</cfif> views <span class="vs-dot">&middot;</span> <a href="videos.cfm?action=author&code=#encodeForUrl(author)#" class="vs-card-author">#encodeForHtml(left(author, 20))#</a>
    </p>
  </div>
</div>
</cfoutput>
