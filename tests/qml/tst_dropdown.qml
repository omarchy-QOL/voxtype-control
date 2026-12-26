import QtQuick
import QtTest
import qs.Commons
import qs.Ui
import "../.." as Plugin
import "../../ui/shared/bar" as BarUi
import "../../ui/shared/panel" as PanelUi
import "../../ui/shared/transcripts" as TranscriptUi
import "../../ui/voxtype" as VoxtypeUi
import "../../ui/hex" as HexUi

TestCase {
  id: test
  name: "DropdownBinding"
  when: true
  width: 360
  height: 160
  property bool keyboardCursor: false
  property string selection: ""
  property int passed: 0
  property int unloadCalls: 0
  property int underlyingActivations: 0
  property int statusRefreshes: 0
  property int failures: 0
  property int historyRefreshes: 0
  property int historyCopies: 0
  property int historySelectionCopies: 0
  property string historySelectionText: ""
  property int historyDeletes: 0
  property int historyClears: 0
  property int historyPanelCloses: 0
  property string historyQuery: ""
  property int footerClicks: 0
  property int copyLastClicks: 0
  property color footerYellow: "#e0af68"
  property alias fixtureService: service
  property var controlRows: [[dropdown, notice], [tooltip]]
  readonly property var actions: [].concat.apply([], controlRows)

  PanelUi.ApplySelectionButton {
    id: applyButton
    visible: false
    width: 400
    label: "Apply model/language"
    foreground: "#eeeeee"
    checkColor: "#00ff00"
    busyColor: colors.warning
  }

  BarUi.StateColors { id: colors; theme.path: "" }
  BarUi.ReloadIcon {
    id: reloadIcon
    width: 18
    height: 18
    text: "󰍬"
    pulsing: service.reloading || service.recordingFailure
    color: service.recordingFailure ? colors.warning
      : service.reloading ? colors.warning
      : service.readyFlash ? colors.ready : "#eeeeee"
  }
  PanelUi.Header {
    id: panelHeader
    visible: false
    width: 320
    service: service
    panel: panelFixture
    statusColor: reloadIcon.color
    stateColor: colors.ready
  }
  BarUi.TooltipContent {
    id: tooltip
    visible: false
    model: "Parakeet TDT v3 FP16"
    stateLabel: "Ready"
    stateColor: colors.ready
    toolHint: "R-click:  TUI"
  }

  QtObject {
    id: panelFixture
    property var panelOwner: QtObject { property bool opened: true }
    property var voxtype: service
    property var backendUi: QtObject {
      readonly property string toolShortcut: "v"
      readonly property string toolSuffix: "oxtype tui"
    }
    property var backendTools: [voxtypeUi, hexUi]
    property var historyService: null
    property var actions: []
    property int actionIndex: 0
    property var bar: null
    property color foreground: "#ffffff"
    property color dim: "#888888"
    property color urgent: "#ff0000"
    property color ready: "#00ff00"
    property color warning: "#ffff00"
    property string fontFamily: "monospace"
    property string draftModelId: ""
    property string draftLanguage: ""
    property var languageOptions: []
    property var selectedModel: null
    property bool canApply: false
    property bool showLastCopyNotice: false
    property int tools: 0
    signal configureRequested
    function focusControls() {}
    function openHistory() {}
    function cursorOn(action) { return panelOwner.opened && actionIndex === actions.indexOf(action) }
    function trackHover(action, hovered) { if (hovered) actionIndex = actions.indexOf(action) }
    onConfigureRequested: tools++
  }

  VoxtypeUi.Backend { id: voxtypeUi }
  HexUi.Backend { id: hexUi }

  PanelUi.Body {
    id: bodyFixture
    visible: false
    width: 360
    panel: panelFixture
  }

  PanelUi.Footer {
    id: footerFixture
    visible: false
    panel: panelFixture
  }

  Plugin.Service {
    id: service
    follower.running: false
    backend: "voxtype"
    poll.running: false
    function refreshMetadata() {}
    function refreshStatus() { test.statusRefreshes++ }
    function unload() { test.unloadCalls++ }
  }

  PanelKeyCatcher {
    width: 320
    blocked: unloadPicker.active
    onActivateRequested: test.underlyingActivations++
    Loader {
      id: unloadPicker
      active: false
      width: item ? Math.min(Style.space(440), item.implicitWidth) : 320
      sourceComponent: Component {
        PanelUi.UnloadModel {
          service: test.fixtureService
          onCancelled: unloadPicker.active = false
        }
      }
    }
  }

  TranscriptUi.TranscriptHistory {
    id: historyView
    visible: false
    width: 440
    service: historyFixture
    onPanelCloseRequested: test.historyPanelCloses++
  }

  QtObject {
    id: historyFixture
    property var entries: []
    property bool busy: false
    property string error: ""
    property string warning: ""
    property string notice: ""
    signal copied(string transcriptId)
    signal changed()
    function refresh(query) { test.historyRefreshes++; test.historyQuery = query }
    function copy(id) { test.historyCopies++; test.historyQuery = id }
    function copySelection(text) {
      test.historySelectionCopies++
      test.historySelectionText = text
    }
    function remove(id) { test.historyDeletes++; test.historyQuery = id }
    function clear() { test.historyClears++ }
  }

  Row {
    id: actionRowFixture
    visible: false
    spacing: Style.space(6)
    Button { id: tuiAction; text: "TUI"; iconText: "󰒓"; bordered: true }
    Button { id: settingsAction; text: "Settings"; iconText: "󰷈"; bordered: true }
    Button { id: replacementsAction; text: "Replacements"; iconText: "󰛔"; bordered: true }
    Button { id: transcriptsAction; text: "Transcripts"; iconText: "󰈙"; bordered: true }
  }

  Row {
    id: shortcutFooterFixture
    visible: false
    y: 120
    z: 100
    spacing: Style.space(12)
    PanelUi.FooterShortcut {
      id: footerTui
      shortcut: "v"; suffix: "oxtype tui"
      foreground: "#888888"; shortcutColor: test.footerYellow
      onClicked: test.footerClicks++
    }
    PanelUi.FooterShortcut {
      id: footerSettings
      shortcut: "s"; suffix: "ettings"
      foreground: "#888888"; shortcutColor: test.footerYellow
    }
    PanelUi.FooterShortcut {
      id: footerReplacements
      shortcut: "r"; suffix: "eplacements"
      foreground: "#888888"; shortcutColor: test.footerYellow
    }
    PanelUi.FooterShortcut {
      id: footerTranscripts
      shortcut: "t"; suffix: "ranscripts"
      foreground: "#888888"; shortcutColor: test.footerYellow
    }
  }

  Row {
    id: primaryActionsFixture
    visible: false
    y: 70
    z: 101
    readonly property real naturalWidth: compactApply.implicitWidth + copyLast.implicitWidth + spacing
    width: Math.max(Style.space(360), shortcutFooterFixture.implicitWidth, naturalWidth)
    height: Math.max(compactApply.implicitHeight, copyLast.implicitHeight)
    spacing: Style.space(6)
    PanelUi.ApplySelectionButton {
      id: compactApply
      width: (parent.width - parent.spacing) * implicitWidth / (compactApply.implicitWidth + copyLast.implicitWidth)
      height: parent.height
      label: "Apply model/language"
      bordered: true
    }
    PanelUi.CopyLastTranscriptButton {
      id: copyLast
      width: parent.width - compactApply.width - parent.spacing
      height: parent.height
      bordered: true
      shortcutColor: test.footerYellow
      onClicked: test.copyLastClicks++
    }
  }

  function test_primary_actions_fit_without_clipping_and_have_equal_heights() {
    wait(0)
    compare(compactApply.height, copyLast.height)
    verify(compactApply.width >= compactApply.implicitWidth)
    verify(copyLast.width >= copyLast.implicitWidth)
    verify(primaryActionsFixture.naturalWidth < actionRowFixture.implicitWidth)
    compare(copyLast.tooltipText, "Copy last transcript\nrecorded to clipboard")
    var lines = copyLast.tooltipText.split("\n")
    compare(lines.length, 2)
    verify(Math.abs(lines[0].length - lines[1].length) <= 2)
    passed++
  }

  function test_zz_copy_last_button_tracks_yellow_and_is_clickable() {
    copyLastClicks = 0
    primaryActionsFixture.parent = test.parent
    primaryActionsFixture.visible = true
    footerYellow = "#ffd166"
    wait(0)
    var key = findChild(copyLast, "copyLastTranscriptKey")
    verify(key !== null)
    compare(key.text, "[C]")
    compare(String(key.color), String(footerYellow))
    var tip = null
    for (const child of copyLast.data) {
      if (child.text === copyLast.tooltipText) tip = child
    }
    verify(tip !== null)
    mouseMove(copyLast, copyLast.width / 2, copyLast.height / 2)
    tryCompare(tip, "visible", true, 1000)
    compare(tip.contentItem.lineCount, 2)
    mouseClick(copyLast, copyLast.width / 2, copyLast.height / 2)
    compare(copyLastClicks, 1)
    copyLast.enabled = false
    mouseClick(copyLast, copyLast.width / 2, copyLast.height / 2)
    compare(copyLastClicks, 1)
    passed++
  }

  PanelUi.NoticeSection {
    id: notice
    width: 320
    message: service.message
    warning: service.messageIsWarning
    warningColor: colors.warning
  }

  PanelUi.GuardedSearchableDropdown {
    id: dropdown
    width: 300
    label: "Models"
    options: ["one", "two"]
    selectedValue: test.selection
    onChanged: function(value) { test.selection = value }
    hasCursor: test.keyboardCursor
  }


  function test_footer_is_narrower_than_the_removed_button_row() {
    wait(0)
    verify(shortcutFooterFixture.implicitWidth > 0)
    verify(shortcutFooterFixture.implicitWidth < actionRowFixture.implicitWidth)
    for (const link of [footerTui, footerSettings, footerReplacements, footerTranscripts]) {
      compare(link.width, link.implicitWidth)
      verify(link.implicitHeight > 0)
    }
    passed++
  }

  // Pointer tests run last to leave the hidden keyboard fixtures undisturbed.
  function test_z_footer_keys_follow_theme_colour_and_links_remain_clickable() {
    footerClicks = 0
    // TestCase is hidden; pointer tests need the visible scene.
    shortcutFooterFixture.parent = test.parent
    shortcutFooterFixture.visible = true
    wait(0)
    var links = [footerTui, footerSettings, footerReplacements, footerTranscripts]
    footerYellow = "#fabd2f"
    wait(0)
    for (const link of links) {
      var key = findChild(link, "shortcutKey")
      verify(key !== null)
      compare(key.text, "[" + link.shortcut + "]")
      compare(String(key.color), String(footerYellow))
    }
    mouseClick(footerTui, footerTui.width / 2, footerTui.height / 2)
    compare(footerClicks, 1)
    footerTui.enabled = false
    mouseClick(footerTui, footerTui.width / 2, footerTui.height / 2)
    compare(footerClicks, 1)
    footerTui.enabled = true
    shortcutFooterFixture.visible = false
    shortcutFooterFixture.parent = test
    passed++
  }

  function test_hover_preserves_keyboard_binding() {
    wait(50)
    keyboardCursor = false
    mouseMove(dropdown, 20, dropdown.height - 10)
    mouseMove(test, 340, 140)
    keyboardCursor = true
    compare(dropdown.hasCursor, true)
    keyboardCursor = false
    compare(dropdown.hasCursor, false)
    passed++
  }

  function test_panel_sections_expose_the_controls_the_panel_navigates() {
    for (var control of [bodyFixture.modelDropdown, bodyFixture.unloadButton,
        bodyFixture.languageDropdown, bodyFixture.applyButton, bodyFixture.copyLastButton,
        footerFixture.configureShortcut, footerFixture.settingsShortcut,
        footerFixture.replacementsShortcut, footerFixture.historyShortcut])
      verify(control)
    compare(footerFixture.configureShortcut.shortcut, "v")
    compare(footerFixture.configureShortcut.suffix, "oxtype tui")
    footerFixture.configureShortcut.enabled = true
    footerFixture.configureShortcut.clicked()
    compare(panelFixture.tools, 1)
    passed++
  }

  function test_header_offers_backends_and_routes_a_choice() {
    var switcher = panelHeader.backendSwitcher
    service.backends = [{ value: "voxtype", label: "Voxtype", reason: "" },
      { value: "hex", label: "Hex", reason: "Install hex-bin to use Hex" }]
    compare(switcher.value, "voxtype")
    compare(switcher.currentLabel(), "Voxtype")
    switcher.changed("hex")
    compare(service.warning, "Install hex-bin to use Hex")
    service.clearWarning()
    service.backends = []
    passed++
  }

  function test_primary_labels_fit_at_their_natural_panel_width() {
    bodyFixture.visible = true
    bodyFixture.width = bodyFixture.primaryActions.naturalWidth
    wait(0)
    compare(findChild(bodyFixture.applyButton, "applyCaption").truncated, false)
    compare(findChild(bodyFixture.copyLastButton, "copyLastCaption").truncated, false)
    bodyFixture.visible = false
    bodyFixture.width = 360
    passed++
  }

  function test_backend_footer_width_stays_constant() {
    var previous = panelFixture.backendUi
    panelFixture.backendUi = voxtypeUi
    wait(0)
    var width = footerFixture.implicitWidth
    panelFixture.backendUi = hexUi
    wait(0)
    compare(footerFixture.implicitWidth, width)
    verify(footerFixture.configureShortcut.width > 0)
    panelFixture.backendUi = previous
    passed++
  }

  function test_follower_wins_over_older_poll() {
    service.updateFollower('{"alt":"recording"}')
    service.updateStatus('{"schema":5,"backend":"voxtype","state":"idle"}')
    compare(service.dictationState, "recording")
    service.followerHealthy = false
    compare(service.dictationState, "idle")
    passed++
  }

  function test_open_focuses_search_for_typing_data() {
    return [
      {tag: "model", options: ["Parakeet", "Canary"], key: Qt.Key_C, match: "Canary"},
      {tag: "language", options: ["English", "German"], key: Qt.Key_R, match: "German"}
    ]
  }

  function test_open_focuses_search_for_typing(data) {
    dropdown.options = data.options
    dropdown.open()
    tryCompare(dropdown, "popupOpen", true)
    wait(0)
    keyClick(data.key)
    tryCompare(dropdown, "filtered", [data.match])
    keyClick(Qt.Key_Q)
    tryCompare(dropdown, "filtered", [])
    compare(dropdown.popupOpen, true)
    dropdown.close()
    tryCompare(dropdown, "popupOpen", false)
    wait(0)
    passed++
  }

  function test_history_open_search_and_browse_never_copy() {
    historyCopies = 0
    historyRefreshes = 0
    historyQuery = ""
    historyFixture.entries = [
      {id: "new", created_at: "2026-09-08T12:00:00Z", model_id: "model", language: "en",
        preview: "Newest transcript", text: "Newest transcript"},
      {id: "old", created_at: "2026-09-08T11:00:00Z", model_id: "model", language: "de",
        preview: "Older needle", text: "Older needle"}
    ]
    historyView.visible = true
    historyView.selectedId = ""
    historyView.activate()
    wait(0)
    historyView.synchronizeSelection()
    compare(historyView.selectedId, "new")
    compare(historyCopies, 0)
    historyView.moveSelection(1)
    compare(historyView.selectedId, "old")
    historyFixture.entries = [
      {id: "newer", created_at: "2026-09-08T13:00:00Z", model_id: "model",
        language: "en", preview: "Background entry", text: "Background entry"},
      {id: "new", created_at: "2026-09-08T12:00:00Z", model_id: "model", language: "en",
        preview: "Newest transcript", text: "Newest transcript"},
      {id: "old", created_at: "2026-09-08T11:00:00Z", model_id: "model", language: "de",
        preview: "Older needle", text: "Older needle"}
    ]
    wait(0)
    compare(historyView.selectedId, "old")
    compare(historyCopies, 0)
    var search = findChild(historyView, "transcriptHistorySearch")
    verify(search !== null)
    search.forceActiveFocus()
    keyClick(Qt.Key_N)
    compare(search.text, "n")
    wait(220)
    compare(historyQuery, "n")
    compare(historyCopies, 0)
    historyView.visible = false
    passed++
  }

  function test_history_deletes_the_transcript_it_asked_about() {
    historyDeletes = 0
    historyFixture.entries = [
      {id: "newer", timestamp: "2026-01-02T00:00:00Z", text: "newer"},
      {id: "oldest", timestamp: "2026-01-01T00:00:00Z", text: "oldest"}
    ]
    historyView.visible = true
    historyView.selectedId = "oldest"
    historyView.requestConfirmation("delete")
    // A new dictation pushes the oldest entry off the limited list.
    historyFixture.entries = [
      {id: "newest", timestamp: "2026-01-03T00:00:00Z", text: "newest"},
      {id: "newer", timestamp: "2026-01-02T00:00:00Z", text: "newer"}
    ]
    historyView.confirmChoice = 0
    historyView.confirm()
    compare(historyDeletes, 1)
    compare(historyQuery, "oldest")

    historyView.selectedId = "newer"
    historyView.requestConfirmation("delete")
    historyRefreshes = 0
    wait(3200)
    compare(historyRefreshes, 0, "the list must hold still behind the question")
    historyView.confirmChoice = 1
    historyView.confirm()
    compare(historyDeletes, 1)
    historyView.visible = false
    passed++
  }

  function test_history_highlight_copies_exact_selection() {
    historySelectionCopies = 0
    historySelectionText = ""
    historyView.copyTextSelection("selected\ntext")
    compare(historySelectionCopies, 1)
    compare(historySelectionText, "selected\ntext")
    historyView.copyTextSelection("")
    compare(historySelectionCopies, 1)
    passed++
  }

  function test_history_long_text_is_mouse_scrollable() {
    historyFixture.entries = [
      {id: "long", created_at: "2026-09-08T11:00:00Z", model_id: "model",
        language: "en", preview: "Long transcript", text: "line\n".repeat(200)}
    ]
    historyView.visible = true
    historyView.selectedId = "long"
    wait(0)
    var scroll = findChild(historyView, "transcriptHistoryTextScroll")
    var scrollBar = findChild(historyView, "transcriptHistoryScrollBar")
    verify(scroll !== null)
    verify(scrollBar !== null)
    verify(scroll.contentHeight > scroll.height)
    verify(scroll.interactive)
    verify(scrollBar.size < 1)
    scroll.contentY = scroll.contentHeight - scroll.height
    verify(scroll.contentY > 0)
    historyView.visible = false
    passed++
  }

  function test_history_copy_feedback_marks_the_copied_row() {
    historyPanelCloses = 0
    historyFixture.entries = [
      {id: "old", created_at: "2026-09-08T11:00:00Z", model_id: "model",
        language: "en", preview: "Example transcript", text: "Example transcript"}
    ]
    historyFixture.notice = ""
    historyView.confirming = ""
    historyView.selectedId = "old"
    historyView.visible = true
    historyView.copyingId = "old"
    historyView.copiedId = ""
    // The real service sets the notice before emitting its success signal.
    historyFixture.notice = "Transcript copied to clipboard"
    historyFixture.copied("old")
    compare(historyView.copyingId, "")
    compare(historyView.copiedId, "old")
    var historyContent = findChild(historyView, "transcriptHistoryContent")
    verify(historyContent !== null)
    historyContent.forceLayout()
    var historyHeight = historyView.height
    tryCompare(historyView, "confirming", "close", 1000)
    compare(historyView.confirmChoice, 0)
    compare(historyView.height, historyHeight)
    var confirmOverlay = findChild(historyView, "transcriptHistoryConfirmOverlay")
    verify(historyContent !== null)
    verify(confirmOverlay !== null)
    verify(!historyContent.enabled)
    compare(confirmOverlay.z, 10)
    compare(confirmOverlay.width, historyView.width)
    compare(confirmOverlay.height, historyView.height)
    keyClick(Qt.Key_L)
    compare(historyView.confirmChoice, 1)
    keyClick(Qt.Key_H)
    compare(historyView.confirmChoice, 0)
    keyClick(Qt.Key_L)
    keyClick(Qt.Key_Escape)
    compare(historyView.confirming, "")
    compare(historyPanelCloses, 0)
    historyFixture.copied("old")
    tryCompare(historyView, "confirming", "close", 1000)
    keyClick(Qt.Key_Return)
    compare(historyPanelCloses, 1)
    historyView.visible = false
    passed++
  }

  function test_history_copy_and_delete_shortcuts_are_explicit() {
    historyCopies = 0
    historyDeletes = 0
    historyClears = 0
    historyView.visible = true
    historyView.activate()
    wait(0)
    historyView.selectedId = "old"
    keyClick(Qt.Key_C, Qt.ControlModifier)
    compare(historyCopies, 0)
    keyClick(Qt.Key_Return)
    compare(historyCopies, 1)
    compare(historyQuery, "old")
    keyClick(Qt.Key_D, Qt.ControlModifier)
    compare(historyView.confirming, "delete")
    historyView.confirmChoice = 1
    historyView.confirm()
    compare(historyDeletes, 0)
    keyClick(Qt.Key_D, Qt.ControlModifier)
    historyView.confirmChoice = 0
    historyView.confirm()
    compare(historyDeletes, 1)
    wait(0)
    keyClick(Qt.Key_D, Qt.ControlModifier | Qt.ShiftModifier)
    compare(historyView.confirming, "clear")
    historyView.confirmChoice = 0
    historyView.confirm()
    compare(historyClears, 1)
    var footer = findChild(historyView, "transcriptHistoryFooter")
    verify(footer !== null)
    compare(footer.width, historyView.width)
    for (const line of footer.children)
      verify(line.implicitWidth <= footer.width)
    historyView.visible = false
    passed++
  }

  function cleanup() {
    historyView.visible = false
    historyView.confirming = ""
    historyFixture.notice = ""
    primaryActionsFixture.visible = false
    primaryActionsFixture.parent = test
    copyLast.enabled = true
    shortcutFooterFixture.visible = false
    shortcutFooterFixture.parent = test
    footerTui.enabled = true
    if (qtest_results.failed) {
      failures++
      console.error("VOXTYPE_CASE_FAILED: " + qtest_results.functionName + " " + qtest_results.dataTag)
    }
  }

  function cleanupTestCase() {
    if (failures === 0 && passed === 34) console.log("VOXTYPE_QML_TESTS_PASSED")
    else console.error("VOXTYPE_QML_TESTS_FAILED: " + passed)
  }

  function test_selection_stays_bound_after_selecting_then_reopening_data() {
    return [
      {tag: "model", before: "Parakeet", after: "Canary", key: Qt.Key_C},
      {tag: "language", before: "Automatic", after: "German", key: Qt.Key_G}
    ]
  }

  function test_selection_stays_bound_after_selecting_then_reopening(data) {
    dropdown.options = [data.before, data.after]
    for (var i = 0; i < 3; i++) {
      selection = data.before
      dropdown.open()
      wait(0)
      keyClick(data.key)
      keyClick(Qt.Key_Return)
      compare(selection, data.after)
      selection = data.before
      compare(dropdown.value, data.before)
      selection = ""
      compare(dropdown.value, "")
      selection = data.after
      compare(dropdown.value, data.after)
    }
    passed++
  }

  function test_reload_feedback_waits_for_fresh_ready_and_expires() {
    colors.load('yellow = "#e5c07b"')
    service.readyTimer.stop()
    service.operation = "apply"
    service.operationBusy = true
    service.reloadState = "loading"
    service.followerHealthy = false
    service.updateStatus('{"schema":5,"backend":"voxtype","loaded":true,"endpoint_ready":true,"busy":true}')
    verify(service.reloading)
    compare(reloadIcon.color, colors.warning)
    compare(String(reloadIcon.color), "#e5c07b")
    service.statusProcess.epoch = service.revision
    service.operationBusy = false
    service.finishAction(true, "")
    var refreshes = statusRefreshes
    service.statusProcess.exited(0, 0)
    compare(statusRefreshes, refreshes + 1)
    verify(service.reloading)
    verify(!service.readyFlash)
    service.updateStatus('{"schema":5,"backend":"voxtype","state":"idle","loaded":true,"endpoint_ready":true,"processes_active":true}')
    verify(!service.reloading)
    verify(service.readyFlash)
    compare(reloadIcon.color, colors.ready)
    compare(service.stateLabel, "Ready")
    compare(service.busy, false)
    compare(service.controlAvailable, true)
    compare(service.readyTimer.interval, 1000)
    wait(250)
    verify(service.readyFlash)
    tryCompare(service, "readyFlash", false, 1500)
    compare(String(reloadIcon.color), "#eeeeee")
    passed++
  }

  function test_reload_failures_and_unload_do_not_flash_success() {
    service.readyTimer.stop()
    service.operation = "apply"
    service.reloadState = "loading"
    service.finishAction(false, "Load failed")
    compare(service.reloading, false)
    service.updateStatus('{"schema":5,"backend":"voxtype","state":"idle","loaded":true,"endpoint_ready":true}')
    compare(service.readyFlash, false)
    service.resolveFailure("apply")
    service.reloadState = "loading"
    service.updateStatus('{"schema":5,"backend":"voxtype","state":"idle","loaded":true,"endpoint_ready":true}')
    compare(service.readyFlash, false)
    service.reloadState = "loading"
    service.finishAction(true, "")
    service.updateStatus('{"schema":5,"backend":"voxtype","state":"stopped","loaded":false,"endpoint_ready":false}')
    compare(service.reloading, false)
    compare(service.readyFlash, false)
    service.operation = "unload"
    service.finishAction(true, "")
    compare(service.readyFlash, false)
    passed++
  }

  function test_reload_pulse_repeats_and_resets_without_changing_glyph() {
    service.readyTimer.stop()
    for (var duration of [150, 750, 1200]) {
      service.reloadState = "loading"
      wait(duration)
      verify(reloadIcon.scale > 1 && reloadIcon.scale <= 1.08)
      verify(reloadIcon.opacity >= 0.75 && reloadIcon.opacity <= 1)
      compare(reloadIcon.text, "󰍬")
      service.reloadState = ""
      compare(reloadIcon.scale, 1)
      compare(reloadIcon.opacity, 1)
    }
    var glyph = reloadIcon.children[0]
    compare(glyph.renderType, Text.CurveRendering)
    passed++
  }

  function test_record_failure_pulses_yellow_and_expires() {
    colors.load('yellow = "#e5c07b"')
    service.reloadState = ""
    service.readyTimer.stop()
    service.recordingFailureTimer.interval = 100
    service.showRecordingFailure("Selected microphone jack is disconnected")
    verify(service.recordingFailure)
    compare(service.stateLabel, "Recording failed")
    compare(String(reloadIcon.color), "#e5c07b")
    verify(reloadIcon.pulsing)
    wait(30)
    verify(reloadIcon.scale > 1)
    tryCompare(service, "recordingFailure", false, 500)
    compare(reloadIcon.pulsing, false)
    compare(String(reloadIcon.color), "#eeeeee")
    service.clearWarning()
    passed++
  }

  TextMetrics {
    id: reloadMetrics
    text: reloadIcon.text
    font: reloadIcon.children[0].font
  }

  function test_reload_glyph_is_optically_centered_at_both_icon_sizes() {
    service.reloadState = ""
    var glyph = reloadIcon.children[0]
    for (var size of [10, 13]) {
      reloadIcon.fontSize = size
      wait(0)
      var center = glyph.x + reloadMetrics.tightBoundingRect.x
        + reloadMetrics.tightBoundingRect.width / 2
      verify(Math.abs(center - reloadIcon.width / 2) < 0.01)
    }
    reloadIcon.fontSize = 13
    passed++
  }

  function test_qml_navigation_array_and_object_identity() {
    compare(actions.length, 3)
    compare(actions[0], dropdown)
    compare(actions[1], notice)
    compare(controlRows[1].indexOf(actions[2]), 0)
    passed++
  }

  function test_apply_label_and_check_have_independent_colours() {
    var row = applyButton.children[applyButton.children.length - 1]
    compare(String(row.children[0].color), "#00ff00")
    compare(String(row.children[1].color), "#eeeeee")
    compare(row.children[1].horizontalAlignment, Text.AlignLeft)
    verify(row.x < applyButton.width / 4)
    applyButton.enabled = false
    compare(String(row.children[0].color), "#eeeeee")
    passed++
  }

  function test_busy_warning_survives_failed_process_exit() {
    service.operationBusy = true
    service.reportFailure("dictation-control: Dictation is busy switching or recording", "apply")
    service.operationBusy = false
    compare(service.warningKind, "busy")
    compare(service.messageIsWarning, true)
    service.clearWarning()
    passed++
  }

  function test_checkmark_resets_after_spinner_stops() {
    var row = applyButton.children[applyButton.children.length - 1]
    var icon = row.children[0]
    applyButton.visible = true
    for (var duration of [110, 230, 410]) {
      applyButton.spinning = true
      colors.load('yellow = "#abcdef"')
      compare(icon.color, colors.warning)
      colors.load('color3 = "#fedcba"')
      compare(icon.color, colors.warning)
      wait(duration)
      verify(icon.rotation > 0)
      applyButton.spinning = false
      compare(icon.rotation, 0)
      compare(icon.text, "󰄬")
      wait(50)
      compare(icon.rotation, 0)
    }
    applyButton.visible = false
    passed++
  }

  function test_confirmation_width_tracks_prompt_and_caps_long_names() {
    service.modelId = "sizing"
    service.loaded = true
    service.modelOptions = [{value: "sizing", label: "Q8"}]
    unloadPicker.active = true
    wait(0)
    var content = unloadPicker.item.children[0]
    var question = content.children[0]
    var buttons = content.children[1]
    compare(unloadPicker.width, Style.space(160))
    service.modelOptions = [{value: "sizing", label: "Parakeet TDT v3 FP16"}]
    wait(0)
    compare(unloadPicker.width, Math.ceil(question.implicitWidth))
    compare(buttons.width, Math.ceil(question.implicitWidth))
    compare(buttons.children[0].width, buttons.children[1].width)
    service.modelOptions = [{value: "sizing", label: "A very long model name ".repeat(8)}]
    wait(0)
    compare(unloadPicker.width, Style.space(440))
    compare(question.wrapMode, Text.NoWrap)
    compare(question.elide, Text.ElideRight)
    verify(question.height < question.font.pixelSize * 2)
    unloadPicker.active = false
    passed++
  }

  function test_unload_confirmation_uses_runtime_model() {
    service.modelOptions = [{value: "active", label: "Canary Q8"}]
    service.modelId = "active"
    service.loaded = true
    service.polledState = "idle"
    unloadPicker.active = true
    wait(0)
    compare(unloadPicker.item.prompt, "Unload Canary Q8?")
    compare(unloadPicker.item.choice, 1)
    keyClick(Qt.Key_Return)
    compare(unloadPicker.active, false)
    compare(unloadCalls, 0)
    compare(underlyingActivations, 0)
    unloadPicker.active = true
    wait(0)
    keyClick(Qt.Key_H)
    compare(unloadPicker.item.choice, 0)
    keyClick(Qt.Key_Return)
    compare(unloadCalls, 1)
    service.actionFinished("unload", true)
    compare(unloadPicker.active, false)
    unloadPicker.active = true
    wait(0)
    keyClick(Qt.Key_Q)
    compare(unloadPicker.active, false)
    passed++
  }

  function test_notice_lifecycle() {
    service.warningTimer.interval = 50
    service.followerHealthy = false
    service.polledState = "recording"
    service.request(["apply", "fixture", "auto"])
    compare(service.warningKind, "dictation")
    compare(service.applyProcess.running, false)
    compare(notice.warning, true)
    service.polledState = "idle"
    compare(service.warning, "")
    service.warn("Temporary warning", "")
    tryCompare(service, "warning", "")
    service.reportFailure("dictation-control: voxtype-control: Missing model", "apply")
    compare(notice.message, "Missing model")
    compare(notice.warning, false)
    wait(100)
    service.updateStatus('{"schema":5,"backend":"voxtype","state":"idle","endpoint_ready":true}')
    compare(service.error, "Missing model")
    service.operation = "apply"
    service.finishAction(true, "")
    compare(service.message, "")
    compare(notice.visible, false)
    passed++
  }

  function test_tooltip_layout_and_theme_colours() {
    colors.load('color2 = "#112233"\nyellow = "#445566"\ngreen = "#778899"')
    compare(String(colors.ready), "#778899")
    compare(String(colors.warning), "#445566")
    wait(0)
    var left = tooltip.children[0]
    var hints = tooltip.children[1]
    compare(left.children[0].text, tooltip.model)
    compare(left.children[1].text, tooltip.stateLabel)
    compare(left.children[1].color, colors.ready)
    compare(left.children[0].x, left.children[1].x)
    compare(left.y, hints.y)
    verify(hints.x >= left.x + left.width + tooltip.spacing)
    compare(hints.text, "L-click: Menu\nR-click:  TUI")
    compare(hints.horizontalAlignment, Text.AlignRight)
    colors.load('color2 = "#abcdef"\ncolor3 = "#fedcba"')
    compare(String(colors.ready), "#abcdef")
    compare(String(colors.warning), "#fedcba")
    tooltip.stateLabel = "Switching"
    tooltip.stateColor = colors.warning
    compare(left.children[1].text, "Switching")
    compare(left.children[1].color, colors.warning)
    passed++
  }

  function test_hardware_survives_all_model_transitions() {
    service.modelOptions = [{value: "test", label: "Test model"}]
    service.updateHardware('{"schema":5,"gpus":["Intel","AMD Radeon RX 6400"],"preferred_gpu":"RX 6400"}')
    for (var state of ["stopped", "loading", "idle", "recording", "failed", "idle"]) {
      service.updateStatus(JSON.stringify({schema: 5, backend: "voxtype", state: state,
        loaded: state !== "stopped" && state !== "failed", execution_device: null}))
      compare(service.hardwareLabel, "AMD Radeon RX 6400")
      compare(service.hardwareProcess.running, false)
    }
    service.statusError = "Status unavailable"
    compare(service.hardwareLabel, "AMD Radeon RX 6400")
    service.statusError = ""
    service.updateHardware('{"schema":5,"gpus":["Intel"],"preferred_gpu":""}')
    compare(service.hardwareLabel, "Intel")
    service.updateHardware('{"schema":5,"gpus":["Intel","AMD"],"preferred_gpu":""}')
    compare(service.hardwareLabel, "2 GPUs (selection unclear)")
    service.hardwareProcess.exited(1, 0)
    compare(service.hardwareLabel, "GPU unavailable")
    compare(service.controlAvailable, true)
    service.updateHardware('{"schema":5,"gpus":["Intel"],"preferred_gpu":""}')
    compare(service.hardwareLabel, "Intel")
    passed++
  }
}
