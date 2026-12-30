<cfparam name="commentPageNum" default="1">
<cfparam name="commentPageSize" default="10">
<cfparam name="commentTotal" default="0">
<cfparam name="commentNextToken" default="">
<cfparam name="commentVideoId" default="">
<cfset _commentStart = ((val(commentPageNum) - 1) * val(commentPageSize)) + 1>
<cfset _commentEnd = _commentStart + getComment.recordCount - 1>
<cfif getComment.recordCount EQ 0>
	<cfset _commentStart = 0>
	<cfset _commentEnd = 0>
</cfif>
<cfif val(commentTotal) LT _commentEnd>
	<cfset commentTotal = _commentEnd>
</cfif>
<cfoutput>
<div id="vs-comments" class="vs-comments" data-video-id="#encodeForHtmlAttribute(commentVideoId)#" data-endpoint="#encodeForHtmlAttribute(request.absoluteURL)#comments.cfm" data-page="#val(commentPageNum)#" data-page-size="#val(commentPageSize)#" data-total="#val(commentTotal)#" data-next-token="#encodeForHtmlAttribute(commentNextToken)#">
  <div class="vs-comments-head">
    <h6 class="mb-0">Comments (#numberFormat(commentTotal)#)</h6>
    <span class="vs-comments-status text-muted small">
      <cfif getComment.recordCount>
        Page #val(commentPageNum)# | #getComment.recordCount# comments
      <cfelse>
        No comments to show
      </cfif>
    </span>
  </div>
  <cfif getComment.recordCount>
    <div class="vs-video-comments">
      <cfloop query="getComment">
        <article class="vs-comment">
          <div class="vs-comment-meta">
            <cfif len(trim(authorurl))>
              <a href="videos.cfm?action=author&amp;code=#encodeForUrl(authorurl)#" class="vs-comment-author">#encodeForHtml(author)#</a>
            <cfelse>
              <span class="vs-comment-author">#encodeForHtml(author)#</span>
            </cfif>
            <time class="vs-comment-date" datetime="#encodeForHtmlAttribute(published)#">#encodeForHtml(request.sanitize.displayDateTime(published))#</time>
          </div>
          <div class="vs-comment-body">#ParagraphFormat(ActivateURL(content))#</div>
        </article>
      </cfloop>
    </div>
    <cfif val(commentPageNum) GT 1 OR len(trim(commentNextToken))>
      <div class="vs-comments-pager">
        <button type="button" class="btn btn-sm btn-outline-secondary js-comments-prev" <cfif val(commentPageNum) LTE 1>disabled</cfif>>Previous</button>
        <button type="button" class="btn btn-sm btn-outline-primary js-comments-next" <cfif NOT len(trim(commentNextToken))>disabled</cfif>>Next</button>
      </div>
    </cfif>
  <cfelse>
    <div class="text-center py-4 text-muted">
      <img src="images/smilo.png" alt="" class="vs-empty-img-sm"><br>
      No comments yet.
    </div>
  </cfif>
</div>
</cfoutput>
