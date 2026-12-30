<cfinvoke component="#request.cfcPath#.video" method="getCats" returnvariable="showcats"/>
<ul class="list-group list-group-flush">
<cfoutput query="showcats">
  <li class="list-group-item list-group-item-action"><a href="videos.cfm?action=categories&catname=#encodeForUrl(catname)#&ID=#Val(catID)#" class="text-decoration-none">#encodeForHtml(catname)#</a></li>
</cfoutput>
</ul>
