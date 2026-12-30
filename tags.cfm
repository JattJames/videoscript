<cfinvoke component="#request.cfcPath#.video" method="getTags" getmain="1" returnvariable="showTags"/>
<ul class="list-group list-group-flush">
<cfoutput query="showTags">
  <li class="list-group-item list-group-item-action"><a href="videos.cfm?action=tags&tagname=#encodeForUrl(tagname)#&tID=#Val(ID)#" class="text-decoration-none">#encodeForHtml(tagname)#</a></li>
</cfoutput>
</ul>
