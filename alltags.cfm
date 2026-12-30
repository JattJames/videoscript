<cfinvoke component="#request.cfcPath#.video" method="getTags" getmain="1" returnvariable="allTags"/>

<div class="card">
  <div class="card-header">
    <h5 class="mb-0">All tags</h5>
  </div>
  <div class="card-body">
    <cfif allTags.recordCount>
      <cfoutput><p class="text-muted small mb-3">Browse videos by tag (#allTags.recordCount# tags).</p></cfoutput>
      <ul class="list-group list-group-flush">
        <cfoutput query="allTags">
          <li class="list-group-item list-group-item-action d-flex justify-content-between align-items-center">
            <a href="videos.cfm?action=tags&tagname=#encodeForUrl(tagname)#&tID=#val(ID)#" class="text-decoration-none">#encodeForHtml(tagname)#</a>
            <span class="badge bg-secondary rounded-pill">#val(ID)#</span>
          </li>
        </cfoutput>
      </ul>
    <cfelse>
      <p class="text-muted mb-0">No tags defined yet.</p>
    </cfif>
  </div>
</div>
