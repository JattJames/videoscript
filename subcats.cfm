<cfif Not StructKeyExists(URL,'ID') OR Not len(trim(URL.ID)) OR Not isNumeric(trim(URL.ID)) OR val(URL.ID) LTE 0>
  <p class="list-group-item text-muted small">Choose a category to load subcategories.</p>
<cfelse>
  <cfinvoke component="#request.cfcPath#.video" method="getSubCats" catID="#val(URL.ID)#" view="1" returnvariable="showsubcats"/>
  <ul class="list-group list-group-flush">
    <cfoutput query="showsubcats">
      <cfset modifySubcatName = Replace(SubcatDesc,"%20","+","One")>
      <li class="list-group-item list-group-item-action"><a href="videos.cfm?action=subcategories&subcatname=#encodeForUrl(modifySubcatName)#&subID=#Val(subCatID)#&ID=#Val(catID)#" class="text-decoration-none">#encodeForHtml(SubcatDesc)#</a></li>
    </cfoutput>
  </ul>
</cfif>
