<!---
    YouTube CFC Test Page — uses application.yt (admin.com.yourtube).
    API key is in application.youtubeApiKey (set in Application.cfc from apis table).
--->
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>YouTube CFC Test</title>
    <link rel="stylesheet" href="frontend/assets/bootstrap/css/bootstrap.min.css">
    <style>
        body { padding: 20px; background: #f8f9fa; }
        .test-section { background: #fff; border-radius: 8px; padding: 20px; margin-bottom: 30px; box-shadow: 0 1px 4px rgba(0,0,0,.08); }
        .badge-pass { background: #198754; color: #fff; padding: 3px 8px; border-radius: 4px; font-size: 12px; }
        .badge-fail { background: #dc3545; color: #fff; padding: 3px 8px; border-radius: 4px; font-size: 12px; }
        .video-thumb img { width: 120px; border-radius: 4px; }
        .result-meta { font-size: 12px; color: #666; }
        pre { background: #f1f1f1; padding: 10px; border-radius: 4px; font-size: 12px; overflow-x: auto; }
        .nav-tabs .nav-link { cursor: pointer; }
    </style>
</head>
<body>
  <cfoutput>
<div class="container-fluid">

    <h1 class="mb-1">🎬 YouTube CFC Test Page</h1>
    <p class="text-muted mb-4">Tests all public methods of <code>admin.com.yourtube</code> (application.yt)</p>

    <!--- Use application.yt (same instance as the rest of the site) --->
    <cftry>
      <cfif NOT structKeyExists(application, "yt") OR NOT isObject(application.yt)>
        <cfset application.yt = createObject("component", "admin.com.yourtube").init(dsn=request.dsn, dbUser=request.user, dbPass=request.pass)>
      </cfif>
      <cfset yt = application.yt>
      <div class="alert alert-success">✅ <strong>Using application.yt (admin.com.yourtube)</strong></div>
        <cfset rawKey = yt.getApiKey()>
        <p><strong>API Key resolved to:</strong> <code>#left(rawKey, 10)#...</code> (from application.youtubeApiKey or DB)</p>
        <cfcatch>
            <div class="alert alert-danger">
                ❌ <strong>Failed to get application.yt</strong><br>
                <code>#cfcatch.message# — #cfcatch.detail#</code>
            </div>
            <cfabort>
        </cfcatch>
    </cftry>
    <!--- ══════════════════════════════════════════════
          TAB NAV
    ══════════════════════════════════════════════════ --->
    <ul class="nav nav-tabs mb-3" id="testTabs">
        <li class="nav-item"><a class="nav-link active" data-bs-toggle="tab" href="##tab-search">Search</a></li>
        <li class="nav-item"><a class="nav-link" data-bs-toggle="tab" href="##tab-charts">Charts / Feeds</a></li>
        <li class="nav-item"><a class="nav-link" data-bs-toggle="tab" href="##tab-video">Single Video</a></li>
        <li class="nav-item"><a class="nav-link" data-bs-toggle="tab" href="##tab-channel">Channel / User</a></li>
        <li class="nav-item"><a class="nav-link" data-bs-toggle="tab" href="##tab-comments">Comments</a></li>
        <li class="nav-item"><a class="nav-link" data-bs-toggle="tab" href="##tab-categories">Categories</a></li>
        <li class="nav-item"><a class="nav-link" data-bs-toggle="tab" href="##tab-embed">Embed</a></li>
    </ul>

    <div class="tab-content">

        <!--- ═══════════════ 1. SEARCH ═══════════════ --->
        <div class="tab-pane fade show active" id="tab-search">
            <div class="test-section">
                <h4>getVideosBySearch()</h4>
                <cftry>
                    <cfset t1 = now()>
                    <cfset results = yt.getVideosBySearch(
                        search     = "ColdFusion programming",
                        sort       = "relevance",
                        maxResults = 6
                    )>
                    <cfset elapsed = dateDiff("s", t1, now())>
                    <span class="badge-pass">PASS</span>
                    <span class="result-meta ms-2">#results.recordCount# results in ~#elapsed#s
                        <cfif results.recordCount GT 0>
                            (total reported: #results.total[1]#)
                        </cfif>
                    </span>

                    <div class="row mt-3">
                        <cfloop query="results">
                            <div class="col-md-4 mb-3">
                                <div class="card h-100">
                                    <cfif len(thumbnail_url)>
                                        <img src="#encodeForHtmlAttribute(thumbnail_url)#"
                                             class="card-img-top" alt="#encodeForHtml(title)#"
                                             style="height:140px;object-fit:cover;">
                                    </cfif>
                                    <div class="card-body p-2">
                                        <p class="card-title fw-bold mb-1" style="font-size:13px;">
                                            <a href="https://www.youtube.com/watch?v=#encodeForUrl(ID)#"
                                               target="_blank">#encodeForHtml(title)#</a>
                                        </p>
                                        <p class="result-meta mb-0">
                                            📺 #encodeForHtml(author)#<br>
                                            ⏱ #durationFormatted# &nbsp;|&nbsp; 👁 #numberFormat(viewcount)#<br>
                                            🗂 #encodeForHtml(categories)#
                                        </p>
                                    </div>
                                </div>
                            </div>
                        </cfloop>
                    </div>

                    <!--- Test with time constraint --->
                    <hr>
                    <h6>With time="this_week"</h6>
                    <cftry>
                        <cfset rWeek = yt.getVideosBySearch(search="Lucee CFML", time="this_week", maxResults=3)>
                        <span class="badge-pass">PASS</span>
                        <span class="result-meta ms-2">#rWeek.recordCount# results</span>
                        <cfcatch>
                            <span class="badge-fail">FAIL</span>
                            <code>#cfcatch.message#</code>
                        </cfcatch>
                    </cftry>

                    <cfcatch>
                        <span class="badge-fail">FAIL</span>
                        <pre>#encodeForHtml(cfcatch.message)# — #encodeForHtml(cfcatch.detail)#</pre>
                    </cfcatch>
                </cftry>
            </div>
        </div>

        <!--- ═══════════════ 2. CHARTS ═══════════════ --->
        <div class="tab-pane fade" id="tab-charts">
            <div class="test-section">
                <cfset chartTests = [
                    { label = "getMostViewedVideos()",      method = "mostViewed" },
                    { label = "getTopRatedVideos()",        method = "topRated" },
                    { label = "getMostRecentVideos()",      method = "mostRecent" },
                    { label = "getRecentlyFeaturedVideos()", method = "featured" }
                ]>

                <cfloop array="#chartTests#" index="ct">
                    <h5>#ct.label#</h5>
                    <cftry>
                        <cfif ct.method EQ "mostViewed">
                            <cfset cr = yt.getMostViewedVideos(maxResults=3)>
                        <cfelseif ct.method EQ "topRated">
                            <cfset cr = yt.getTopRatedVideos(maxResults=3)>
                        <cfelseif ct.method EQ "mostRecent">
                            <cfset cr = yt.getMostRecentVideos(maxResults=3)>
                        <cfelse>
                            <cfset cr = yt.getRecentlyFeaturedVideos(maxResults=3)>
                        </cfif>
                        <span class="badge-pass">PASS</span>
                        <span class="result-meta ms-2">#cr.recordCount# results</span>
                        <table class="table table-sm mt-2" style="font-size:12px;">
                            <tr><th>Title</th><th>Views</th><th>Duration</th><th>Channel</th></tr>
                            <cfloop query="cr">
                                <tr>
                                    <td><a href="https://www.youtube.com/watch?v=#encodeForUrl(ID)#" target="_blank">#encodeForHtml(left(title,50))#…</a></td>
                                    <td>#numberFormat(viewcount)#</td>
                                    <td>#durationFormatted#</td>
                                    <td>#encodeForHtml(author)#</td>
                                </tr>
                            </cfloop>
                        </table>
                        <cfcatch>
                            <span class="badge-fail">FAIL</span>
                            <pre>#encodeForHtml(cfcatch.message)#</pre>
                        </cfcatch>
                    </cftry>
                    <hr>
                </cfloop>
            </div>
        </div>

        <!--- ═══════════════ 3. SINGLE VIDEO ═══════════════ --->
        <div class="tab-pane fade" id="tab-video">
            <div class="test-section">
                <h4>getVideo() &amp; getThumbnail()</h4>
                <!--- dQw4w9WgXcQ = Rick Astley - Never Gonna Give You Up (a safe test video) --->
                <cfset testVideoId = "dQw4w9WgXcQ">
                <cftry>
                    <cfset vid = yt.getVideo(testVideoId)>
                    <cfif structIsEmpty(vid)>
                        <span class="badge-fail">FAIL</span> Empty struct returned.
                    <cfelse>
                        <span class="badge-pass">PASS</span>
                        <div class="row mt-3">
                            <div class="col-md-4">
                                <cfset th = yt.getThumbnail(testVideoId)>
                                <cfif len(th.thumb2)>
                                    <img src="#encodeForHtmlAttribute(th.thumb2)#"
                                         class="img-fluid rounded" alt="thumb">
                                </cfif>
                            </div>
                            <div class="col-md-8">
                                <h5>#encodeForHtml(vid.title)#</h5>
                                <table class="table table-sm table-bordered" style="font-size:13px;">
                                    <tr><th>Video ID</th>    <td>#encodeForHtml(vid.ID)#</td></tr>
                                    <tr><th>Channel</th>     <td>#encodeForHtml(vid.author)#</td></tr>
                                    <tr><th>Duration</th>    <td>#encodeForHtml(vid.durationFormatted)# (#vid.duration#s)</td></tr>
                                    <tr><th>Views</th>       <td>#numberFormat(vid.viewcount)#</td></tr>
                                    <tr><th>Comments</th>    <td>#numberFormat(vid.numcomments)#</td></tr>
                                    <tr><th>Published</th>   <td>#encodeForHtml(vid.published)#</td></tr>
                                    <tr><th>Category</th>    <td>#encodeForHtml(vid.categories)#</td></tr>
                                    <tr><th>Keywords</th>    <td>#encodeForHtml(left(vid.keywords, 100))#…</td></tr>
                                    <tr><th>Description</th> <td>#encodeForHtml(left(vid.description, 200))#…</td></tr>
                                </table>
                            </div>
                        </div>
                    </cfif>
                    <cfcatch>
                        <span class="badge-fail">FAIL</span>
                        <pre>#encodeForHtml(cfcatch.message)# — #encodeForHtml(cfcatch.detail)#</pre>
                    </cfcatch>
                </cftry>
            </div>
        </div>

        <!--- ═══════════════ 4. CHANNEL / USER ═══════════════ --->
        <div class="tab-pane fade" id="tab-channel">
            <div class="test-section">
                <h4>getVideosByUser() &amp; getProfile() &amp; getPlaylists()</h4>
                <cfset testUser = "GoogleDevelopers">
                <h6>getVideosByUser("#testUser#")</h6>
                <cftry>
                    <cfset uvideos = yt.getVideosByUser(testUser)>
                    <span class="badge-pass">PASS</span>
                    <span class="result-meta ms-2">#uvideos.recordCount# videos</span>
                    <table class="table table-sm mt-2" style="font-size:12px;">
                        <tr><th>Title</th><th>Views</th><th>Published</th></tr>
                        <cfset rowNum = 0>
                        <cfloop query="uvideos">
                            <cfset rowNum++>
                            <cfif rowNum GT 5><cfbreak></cfif>
                            <tr>
                                <td><a href="https://www.youtube.com/watch?v=#encodeForUrl(ID)#" target="_blank">#encodeForHtml(left(title,60))#</a></td>
                                <td>#numberFormat(viewcount)#</td>
                                <td>#left(published, 10)#</td>
                            </tr>
                        </cfloop>
                    </table>
                    <cfcatch>
                        <span class="badge-fail">FAIL</span>
                        <pre>#encodeForHtml(cfcatch.message)#</pre>
                    </cfcatch>
                </cftry>

                <hr>
                <h6>getProfile("#testUser#")</h6>
                <cftry>
                    <cfset prof = yt.getProfile(testUser)>
                    <span class="badge-pass">PASS</span>
                    <pre>#encodeForHtml(serializeJSON(prof))#</pre>
                    <cfcatch>
                        <span class="badge-fail">FAIL</span>
                        <pre>#encodeForHtml(cfcatch.message)#</pre>
                    </cfcatch>
                </cftry>
            </div>
        </div>

        <!--- ═══════════════ 5. COMMENTS ═══════════════ --->
        <div class="tab-pane fade" id="tab-comments">
            <div class="test-section">
                <h4>getComments()</h4>
                <cfset testVideoId = "dQw4w9WgXcQ">
                <cftry>
                    <cfset comments = yt.getComments(testVideoId)>
                    <span class="badge-pass">PASS</span>
                    <span class="result-meta ms-2">#comments.recordCount# comments loaded</span>
                    <table class="table table-sm mt-2" style="font-size:12px;">
                        <tr><th>Author</th><th>Comment</th><th>Date</th></tr>
                        <cfloop query="comments">
                            <tr>
                                <td>#encodeForHtml(author)#</td>
                                <td>#encodeForHtml(left(content, 120))#…</td>
                                <td>#left(published, 10)#</td>
                            </tr>
                        </cfloop>
                    </table>
                    <cfcatch>
                        <span class="badge-fail">FAIL</span>
                        <pre>#encodeForHtml(cfcatch.message)# — #encodeForHtml(cfcatch.detail)#</pre>
                    </cfcatch>
                </cftry>
            </div>
        </div>

        <!--- ═══════════════ 6. CATEGORIES ═══════════════ --->
        <div class="tab-pane fade" id="tab-categories">
            <div class="test-section">
                <h4>getCategories()</h4>
                <cftry>
                    <cfset cats = yt.getCategories("US")>
                    <span class="badge-pass">PASS</span>
                    <span class="result-meta ms-2">#arrayLen(cats)# categories</span>
                    <div class="mt-2">
                        <cfloop array="#cats#" index="cat">
                            <span class="badge bg-secondary me-1 mb-1">#encodeForHtml(cat)#</span>
                        </cfloop>
                    </div>
                    <cfcatch>
                        <span class="badge-fail">FAIL</span>
                        <pre>#encodeForHtml(cfcatch.message)#</pre>
                    </cfcatch>
                </cftry>
            </div>
        </div>

        <!--- ═══════════════ 7. EMBED ═══════════════ --->
        <div class="tab-pane fade" id="tab-embed">
            <div class="test-section">
                <h4>getEmbedCode()</h4>
                <cfset testVideoId = "dQw4w9WgXcQ">
                <cfset embedHtml = yt.getEmbedCode(testVideoId)>
                <span class="badge-pass">PASS</span>
                <div class="mt-3">
                    #embedHtml#
                </div>
                <hr>
                <strong>Raw HTML:</strong>
                <pre>#encodeForHtml(embedHtml)#</pre>
            </div>
        </div>

    </div><!--- end tab-content --->

</div>

<!--- ══ DEBUG LOG PANEL ══ --->
<div class="test-section mt-4">
  <h4>🔍 API Debug Log</h4>
  <cfif isDefined("request.youtubeDebugLog") AND arrayLen(request.youtubeDebugLog)>
      <table class="table table-sm table-bordered" style="font-size:11px;">
          <thead class="table-dark">
              <tr>
                  <th style="width:80px">Time</th>
                  <th style="width:70px">Level</th>
                  <th style="width:300px">Message</th>
                  <th>URL Called</th>
                  <th>Detail / Response Body</th>
              </tr>
          </thead>
          <tbody>
              <cfloop array="#request.youtubeDebugLog#" index="entry">
                  <cfset rowClass = "">
                  <cfif entry.level EQ "ERROR">   <cfset rowClass = "table-danger"></cfif>
                  <cfif entry.level EQ "WARN">    <cfset rowClass = "table-warning"></cfif>
                  <cfif entry.level EQ "SUCCESS"> <cfset rowClass = "table-success"></cfif>
                  <tr class="#rowClass#">
                      <td>#timeFormat(entry.ts, "HH:mm:ss")#</td>
                      <td><strong>#entry.level#</strong></td>
                      <td>#encodeForHtml(entry.message)#</td>
                      <td style="word-break:break-all;font-size:10px;">
                          <cfif len(entry.url)>
                              <!--- Mask the key in display --->
                              <cfset displayUrl = reReplaceNoCase(entry.url, "key=([^&]+)", "key=***MASKED***")>
                              <a href="#encodeForHtmlAttribute(entry.url)#" target="_blank">#encodeForHtml(displayUrl)#</a>
                          </cfif>
                      </td>
                      <td style="font-size:10px;word-break:break-all;">
                          <cfif len(entry.detail)>
                              <pre style="margin:0;font-size:10px;max-height:100px;overflow-y:auto;">#encodeForHtml(left(entry.detail, 500))#</pre>
                          </cfif>
                      </td>
                  </tr>
              </cfloop>
          </tbody>
      </table>
  <cfelse>
      <p class="text-muted">No log entries.</p>
  </cfif>
</div>

</cfoutput>
<script src="frontend/assets/bootstrap/js/bootstrap.bundle.min.js"></script>
</body>
</html>
