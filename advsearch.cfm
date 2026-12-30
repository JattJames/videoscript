<cfparam name="url.published_after" default="">
<cfparam name="url.published_before" default="">
<cfset url.published_after = request.sanitize.isoDate(url.published_after)>
<cfset url.published_before = request.sanitize.isoDate(url.published_before)>
<form name="form1" method="get" action="advresults.cfm" class="advsearch-form needs-validation" novalidate>
  <div class="mb-3">
    <label for="searchstring" class="form-label">Keyword</label>
    <input type="text" name="searchstring" id="searchstring" class="form-control" maxlength="255" required placeholder="Enter search keywords">
    <div class="invalid-feedback">Enter a keyword.</div>
  </div>
  <div class="mb-3">
    <label for="select_lang" class="form-label">Language</label>
    <select name="select_lang" id="select_lang" class="form-select">
      <option value="0">Any Language</option>
      <option value="ar">Arabic</option>
      <option value="bg">Bulgarian</option>
      <option value="ca">Catalan</option>
      <option value="zh-cn">Chinese (Simplified)</option>
      <option value="zh-tw">Chinese (Traditional)</option>
      <option value="hr">Croatian</option>
      <option value="cs">Czech</option>
      <option value="da">Danish</option>
      <option value="nl">Dutch</option>
      <option value="en">English</option>
      <option value="et">Estonian</option>
      <option value="fi">Finnish</option>
      <option value="fr">French</option>
      <option value="de">German</option>
      <option value="el">Greek</option>
      <option value="iw">Hebrew</option>
      <option value="hu">Hungarian</option>
      <option value="is">Icelandic</option>
      <option value="it">Italian</option>
      <option value="ja">Japanese</option>
      <option value="ko">Korean</option>
      <option value="lv">Latvian</option>
      <option value="lt">Lithuanian</option>
      <option value="no">Norwegian</option>
      <option value="pl">Polish</option>
      <option value="pt">Portuguese</option>
      <option value="ro">Romanian</option>
      <option value="ru">Russian</option>
      <option value="sr">Serbian</option>
      <option value="sk">Slovak</option>
      <option value="sl">Slovenian</option>
      <option value="es">Spanish</option>
      <option value="sv">Swedish</option>
      <option value="tr">Turkish</option>
    </select>
  </div>
  <div class="mb-3">
    <span class="form-label d-block">Racy</span>
    <div class="form-check form-check-inline">
      <input type="radio" name="racedcondition" id="raced_true" value="True" class="form-check-input">
      <label for="raced_true" class="form-check-label">True</label>
    </div>
    <div class="form-check form-check-inline">
      <input type="radio" name="racedcondition" id="raced_false" value="False" class="form-check-input" checked>
      <label for="raced_false" class="form-check-label">False</label>
    </div>
  </div>
  <div class="mb-3">
    <label for="timeconstraint" class="form-label">Time</label>
    <select name="timeconstraint" id="timeconstraint" class="form-select">
      <option value="all_time" selected>All Time</option>
      <option value="today">Today</option>
      <option value="this_week">This Week</option>
      <option value="this_month">This Month</option>
    </select>
  </div>
  <div class="mb-3">
    <cfset calendarPicker = true>
    <cfinclude template="includes/_month_calendar.cfm">
  </div>
  <div class="mb-3">
    <label for="author" class="form-label">Author</label>
    <input type="text" name="author" id="author" class="form-control" maxlength="120" placeholder="Filter by channel/author">
  </div>
  <div class="mb-3">
    <label for="orderby" class="form-label">Order by</label>
    <select name="orderby" id="orderby" class="form-select">
      <option value="relevance">Relevance</option>
      <option value="published">Published</option>
      <option value="viewCount">View count</option>
      <option value="rating">Rating</option>
    </select>
  </div>
  <div class="mb-0">
    <button type="submit" name="sbtSearch" id="sbtSearch" value="Search Videos" class="btn btn-primary">Search videos</button>
  </div>
</form>
