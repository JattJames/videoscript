<cfif isDefined("session.user") AND structKeyExists(session.user, "id")>
<div class="form-check form-switch vs-editor-toggle">
  <input class="form-check-input" type="checkbox" id="vsEditorToggle" data-editor-toggle checked>
  <label class="form-check-label" for="vsEditorToggle">Rich text editor</label>
</div>
</cfif>
