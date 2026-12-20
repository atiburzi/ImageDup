unit ImageDup.FormSession;

interface

uses
  Winapi.Windows, Winapi.Messages, Winapi.CommCtrl, System.SysUtils, System.Classes, System.Types, System.Generics.Collections, System.UITypes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.Menus, VirtualTrees, VirtualTrees.Types, ImageDup.Scan, ImageDup.FormMain,
  ImageDup.Groups, VirtualTrees.BaseTree, Vcl.ActnList, Vcl.ImgList, System.Actions, Vcl.ToolWin, VirtualTrees.BaseAncestorVCL, VirtualTrees.AncestorVCL;

type
  TNodeKind = (nkGroup, nkFile);

  TReferenceCriterion = (rcHighestQuality, rcHighestResolution, rcLargestFile, rcNewest, rcLowestQuality, rcLowestResolution, rcSmallestFile, rcOldest);

  TGroupSelectionCriterion = (gscAllExceptReference, gscIdenticalToReference, gscDifferentFromReference);
  TImageRelationship = (irReference, irIdentical, irSimilar);

  PNodeData = ^TNodeData;

  TNodeData = record
    Kind: TNodeKind;
    GroupIndex, MemberIndex: Integer;
  end;

  TPreviewPanel = class(TPanel)
  private
    FSelected: Boolean;
    procedure SetSelected(Value: Boolean);
  protected
    procedure Paint; override;
  public
    property Selected: Boolean read FSelected write SetSelected;
  end;

  TPreviewIdentityOverlay = class(TGraphicControl)
  private
    FImageIndex: TImageIndex;
    FImages: TCustomImageList;
    procedure SetImageIndex(Value: TImageIndex);
    procedure SetImages(Value: TCustomImageList);
  protected
    procedure Notification(AComponent: TComponent;
      Operation: TOperation); override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    property ImageIndex: TImageIndex read FImageIndex write SetImageIndex;
    property Images: TCustomImageList read FImages write SetImages;
  end;

  TPreviewCard = class
  public
    Panel: TPreviewPanel;
    Caption: TLabel;
    Image: TImage;
    IdentityIcon: TPreviewIdentityOverlay;
    MemberIndex: Integer;
    InfoText: string;
    constructor Create(Owner: TComponent; Parent: TWinControl);
    destructor Destroy; override;
  end;

  TFullSizeView = class(TCustomControl)
  private
    FPicture: TPicture;
    FOverlayBackground: TBitmap;
    FImageLeft, FImageTop, FImageWidth, FImageHeight: Integer;
    FImageInfoOverlayText, FSelectionOverlayText: string;
    FSelectionOverlayUntil: UInt64;
    FOverlayTimer: TTimer;
    procedure OverlayTimerTimer(Sender: TObject);
    procedure PaintOverlayBackground(const R: TRect; Radius: Integer);
    procedure PaintOverlay(const Text: string; TopLeft: Boolean);
    function WrapOverlayText(const Text: string; MaximumWidth: Integer): string;
    procedure UpdateOverlayTimer;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure ShowImageInfoOverlay(const Text: string);
    procedure ShowSelectionOverlay(const Text: string; DurationMs: Cardinal);
    procedure SetImageBounds(ALeft, ATop, AWidth, AHeight: Integer);
    procedure SetPosition(ALeft, ATop: Integer);
    property Picture: TPicture read FPicture;
    property ImageLeft: Integer read FImageLeft;
    property ImageTop: Integer read FImageTop;
    property ImageWidth: Integer read FImageWidth;
    property ImageHeight: Integer read FImageHeight;
  end;

  TFormSession = class(TForm)
    SetupPanel: TPanel;
    PathsLabel: TLabel;
    PathsMemo: TMemo;
    BrowseButton: TButton;
    ResultsPanel: TPanel;
    ResultsLabel: TLabel;
    ResultsTree: TVirtualStringTree;
    PreviewSplitter: TSplitter;
    PreviewPanel: TPanel;
    PreviewScroll: TScrollBox;
    PollTimer: TTimer;
    OpenSessionDialog: TFileOpenDialog;
    SaveSessionDialog: TFileSaveDialog;
    ExportExcelDialog: TFileSaveDialog;
    MoveFolderDialog: TFileOpenDialog;
    FileOperationMenu: TPopupMenu;
    RecycleSelectedItem: TMenuItem;
    MoveSelectedItem: TMenuItem;
    SelectionMenu: TPopupMenu;
    SetCurrentAsReferenceItem: TMenuItem;
    OpenInExplorerItem: TMenuItem;
    NewSessionFromFolderItem: TMenuItem;
    ContextReferenceSeparatorItem: TMenuItem;
    SetReferenceItem: TMenuItem;
    ReferenceHighestQualityItem: TMenuItem;
    ReferenceHighestResolutionItem: TMenuItem;
    ReferenceLargestFileItem: TMenuItem;
    ReferenceNewestItem: TMenuItem;
    ReferenceLowestQualityItem: TMenuItem;
    ReferenceLowestResolutionItem: TMenuItem;
    ReferenceSmallestFileItem: TMenuItem;
    ReferenceOldestItem: TMenuItem;
    SelectionSeparatorItem: TMenuItem;
    SelectAllExceptReferenceItem: TMenuItem;
    SelectIdenticalToReferenceItem: TMenuItem;
    SelectDifferentFromReferenceItem: TMenuItem;
    ContextSelectionSeparatorItem: TMenuItem;
    SelectOtherGroupsSameFolderItem: TMenuItem;
    SelectOtherGroupsDifferentFolderItem: TMenuItem;
    SafetySelectionSeparatorItem: TMenuItem;
    EnsureUnselectedItem: TMenuItem;
    ClearSelectionsItem: TMenuItem;
    ActionList: TActionList;
    ActionNewSession: TAction;
    ActionLoadSession: TAction;
    ActionBrowse: TAction;
    ActionStartScan: TAction;
    ActionStopScan: TAction;
    ActionShowErrors: TAction;
    ActionDeleteSelected: TAction;
    ActionMoveSelected: TAction;
    ActionOptions: TAction;
    ActionExportExcel: TAction;
    ActionRevalidateFiles: TAction;
    ActionShowSingletonGroups: TAction;
    ActionAbout: TAction;
    ActionSetCurrentAsReference: TAction;
    ActionOpenInExplorer: TAction;
    ActionNewSessionFromFolder: TAction;
    ActionReferenceHighestQuality: TAction;
    ActionReferenceHighestResolution: TAction;
    ActionReferenceLargestFile: TAction;
    ActionReferenceNewest: TAction;
    ActionReferenceLowestQuality: TAction;
    ActionReferenceLowestResolution: TAction;
    ActionReferenceSmallestFile: TAction;
    ActionReferenceOldest: TAction;
    ActionSelectAllExceptReference: TAction;
    ActionSelectIdenticalToReference: TAction;
    ActionSelectDifferentFromReference: TAction;
    ActionSelectOtherGroupsSameFolder: TAction;
    ActionSelectOtherGroupsDifferentFolder: TAction;
    ActionEnsureUnselected: TAction;
    ActionClearSelections: TAction;
    ToolBar: TToolBar;
    ToolButtonNewSession: TToolButton;
    ToolButtonSep1: TToolButton;
    ToolButtonLooadSession: TToolButton;
    ToolButtonSaveSession: TToolButton;
    ToolButtonSep2: TToolButton;
    ToolButtonStartSearch: TToolButton;
    ToolButtonSelectionOptions: TToolButton;
    ToolButtonSep3: TToolButton;
    ToolButtonStopSearch: TToolButton;
    ToolButtonSelectAction: TToolButton;
    ToolButtonErrorDetails: TToolButton;
    ToolButtonOptions: TToolButton;
    ToolButtonSep4: TToolButton;
    ToolButtonSep5: TToolButton;
    ToolButtonExportExcel: TToolButton;
    ToolButtonRevalidateFiles: TToolButton;
    ToolButtonSep6: TToolButton;
    ToolButtonShowSingletonGroups: TToolButton;
    StatusBar: TStatusBar;
    StatusProgress: TProgressBar;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure ActionBrowseExecute(Sender: TObject);
    procedure PathsMemoChange(Sender: TObject);
    procedure ActionStartScanExecute(Sender: TObject);
    procedure ActionStopScanExecute(Sender: TObject);
    procedure PollTimerTimer(Sender: TObject);
    procedure PreviewPanelResize(Sender: TObject);
    procedure ActionShowErrorsExecute(Sender: TObject);
    procedure ResultsTreeGetText(Sender: TBaseVirtualTree; Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType; var CellText: string);
    procedure ResultsTreeGetImageIndex(Sender: TBaseVirtualTree; Node: PVirtualNode; Kind: TVTImageKind; Column: TColumnIndex; var Ghosted: Boolean; var
      ImageIndex: System.UITypes.TImageIndex);
    procedure ResultsTreeHeaderClick(Sender: TVTHeader; const HitInfo: TVTHeaderHitInfo);
    procedure ResultsTreeChange(Sender: TBaseVirtualTree; Node: PVirtualNode);
    procedure ResultsTreeChecked(Sender: TBaseVirtualTree; Node: PVirtualNode);
    procedure ResultsTreeNodeDblClick(Sender: TBaseVirtualTree; const HitInfo: THitInfo);
    procedure ResultsTreeMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ResultsTreeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ResultsTreeMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure SelectionMenuPopup(Sender: TObject);
    procedure PreviewImageClick(Sender: TObject);
    procedure FullSizeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FullSizeMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure FullSizeFormDestroy(Sender: TObject);
    procedure FullSizeFormDeactivate(Sender: TObject);
    procedure FullSizeImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure FullSizeImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure FullSizeImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ActionDeleteSelectedExecute(Sender: TObject);
    procedure ActionMoveSelectedExecute(Sender: TObject);
    procedure ActionSetCurrentAsReferenceExecute(Sender: TObject);
    procedure ActionOpenInExplorerExecute(Sender: TObject);
    procedure ActionNewSessionFromFolderExecute(Sender: TObject);
    procedure PreviewContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
    procedure ActionReferenceHighestQualityExecute(Sender: TObject);
    procedure ActionReferenceHighestResolutionExecute(Sender: TObject);
    procedure ActionReferenceLargestFileExecute(Sender: TObject);
    procedure ActionReferenceNewestExecute(Sender: TObject);
    procedure ActionReferenceLowestQualityExecute(Sender: TObject);
    procedure ActionReferenceLowestResolutionExecute(Sender: TObject);
    procedure ActionReferenceSmallestFileExecute(Sender: TObject);
    procedure ActionReferenceOldestExecute(Sender: TObject);
    procedure ActionSelectAllExceptReferenceExecute(Sender: TObject);
    procedure ActionSelectIdenticalToReferenceExecute(Sender: TObject);
    procedure ActionSelectDifferentFromReferenceExecute(Sender: TObject);
    procedure ActionSelectOtherGroupsSameFolderExecute(Sender: TObject);
    procedure ActionSelectOtherGroupsDifferentFolderExecute(Sender: TObject);
    procedure ActionEnsureUnselectedExecute(Sender: TObject);
    procedure ActionClearSelectionsExecute(Sender: TObject);
    procedure ActionNewSessionExecute(Sender: TObject);
    procedure ActionLoadSessionExecute(Sender: TObject);
    procedure ActionOptionsExecute(Sender: TObject);
    procedure ActionExportExcelExecute(Sender: TObject);
    procedure ActionRevalidateFilesExecute(Sender: TObject);
    procedure ActionShowSingletonGroupsExecute(Sender: TObject);
    procedure ActionAboutExecute(Sender: TObject);
  private
    FWorker: TImageScan;
    FGroups: TList<TImageGroup>;
    FChecked: TDictionary<string, Boolean>;
    FMetricReferences: TDictionary<Integer, string>;
    FErrors: TStringList;
    FPreviewCards: TObjectList<TPreviewCard>;
    FFullSizeForm: TForm;
    FFullSizeView: TFullSizeView;
    FFullSizeClosing, FFullSizeNative, FZoomCursorAvailable: Boolean;
    FFullSizeMemberIndex: Integer;
    FPanStart, FPanImageStart: TPoint;
    FPanning, FPanMoved: Boolean;
    FClosePending, FUpdatingTree, FModified, FCloseApproved: Boolean;
    FSelectedGroup, FSelectedMember: Integer;
    FPreviewMemberCount: Integer;
    FSortColumn: Integer;
    FSortAscending: Boolean;
    FDeleting, FStopping: Boolean;
    FScannedFileCount: Integer;
    FStatusMessage: string;
    FSelectionContextFileName: string;
    FSelectionMenuHasFileContext: Boolean;
    FSessionFileName: string;
    FComparisonQuality: Integer;
    FRecursiveSearch: Boolean;
    FShowSingletonGroups: Boolean;
    FLongOperationDepth: Integer;
    FPreviousCursor: TCursor;
    procedure BeginLongOperation;
    procedure EndLongOperation;
    procedure SetShowSingletonGroups(Value: Boolean);
    procedure RefreshActionStates;
    function HasSearchRoots: Boolean;
    function HasSessionContent: Boolean;
    function GroupIsVisible(const Group: TImageGroup): Boolean;
    function VisibleGroupOrdinal(GroupIndex: Integer): Integer;
    function VisibleGroupCount: Integer;
    function VisibleFileCount: Integer;
    procedure UpdateResultsCaption;
    procedure BuildTree(CaptureCurrent: Boolean = True; const FocusFileOverride: string = '');
    procedure CaptureChecks;
    function FocusedFileName: string;
    procedure ShowNode(Node: PVirtualNode);
    procedure ClearPreviews;
    procedure BuildPreviews(GroupIndex: Integer);
    procedure LayoutPreviews;
    procedure UpdatePreviewSelection;
    procedure LoadPreview(Card: TPreviewCard; const Member: TGroupMember);
    function MemberRelationship(GroupIndex, MemberIndex: Integer): TImageRelationship;
    function MemberClassificationText(GroupIndex, MemberIndex: Integer): string;
    function MemberIdentityImageName(GroupIndex, MemberIndex: Integer): string;
    procedure UpdatePreviewIdentityIcon(Card: TPreviewCard; GroupIndex,
      MemberIndex: Integer);
    procedure PositionPreviewIdentityIcon(Card: TPreviewCard);
    procedure CloseFullSize(Deferred: Boolean);
    function DisplayFullSizeMember(MemberIndex: Integer; PreserveExplicitNativeMode: Boolean): Boolean;
    function NavigateFullSize(Direction: Integer): Boolean;
    function NavigateFullSizeGroup(Direction: Integer): Boolean;
    procedure ToggleFullSizeSelection;
    procedure SetFullSizeMode(NativeSize: Boolean);
    procedure SetFullSizeImagePosition(ALeft, ATop: Integer);
    function FullSizeImageContains(X, Y: Integer): Boolean;
    procedure ApplyReferenceCriterion(Criterion: TReferenceCriterion);
    procedure ApplyGroupSelection(Criterion: TGroupSelectionCriterion);
    procedure ApplyFolderSelection(SameFolder: Boolean);
    procedure RecalculateReferenceMetrics(var Group: TImageGroup);
    function ResolveSelectionContext(out GroupIndex, MemberIndex: Integer): Boolean;
    function SelectionContextValid: Boolean;
    procedure ShowSelectionMenuAt(const ScreenPoint: TPoint; ContextGroup, ContextMember: Integer);
    function NavigateToAdjacentGroup(Direction: Integer): Boolean;
    procedure SortGroupsBySize(Ascending: Boolean);
    procedure SortMembers(Column: Integer; Ascending: Boolean);
    function HasCheckedFiles: Boolean;
    function CheckedFileBytes: Int64;
    function CheckedFileCount: Integer;
    procedure UpdateCheckedSizeStatus;
    procedure SetStatusMessage(const Value: string);
    procedure SetModified(Value: Boolean);
    procedure InitializeStatusBar;
    procedure SetProgressVisible(Value: Boolean);
    procedure UpdateStatusBarLayout;
    procedure RemoveFilesFromSession(const FileNames: TArray<string>);
    function SelectedFiles: TArray<string>;
    procedure UpdateMovedFiles(const MovedFiles: TDictionary<string, string>);
  public
    procedure SetSearchOptions(AQuality: Integer; ARecursive: Boolean);
    property Worker: TImageScan read FWorker;
    property ScannedFileCount: Integer read FScannedFileCount;
    property SelectedFileBytes: Int64 read CheckedFileBytes;
    property SelectedFileCount: Integer read CheckedFileCount;
    property ComparisonQuality: Integer read FComparisonQuality;
    property RecursiveSearch: Boolean read FRecursiveSearch;
    function PreviewCardCount: Integer;
    function PreviewCard(Index: Integer): TPreviewCard;
    function FullSizeVisible: Boolean;
    function FullSizeUsesNativeDimensions: Boolean;
    function FullSizeUsesZoomCursor: Boolean;
    procedure SaveSessionToFile(const FileName: string);
    procedure LoadSessionFromFile(const FileName: string);
    procedure ExportResultsToFile(const FileName: string);
    procedure SetReferenceFile(const FileName: string);
    procedure InitializeUntitled(const ACaption: string);
    procedure InitializeSearchFolder(const Folder: string);
    procedure LoadDocument(const FileName: string);
    procedure SaveDocument(const FileName: string);
    function CanSaveDocument: Boolean;
    function IsBusy: Boolean;
    function PrepareForClose: Boolean;
    procedure CancelPreparedClose;
    procedure ShowApplicationHint(const Value: string);
    property Modified: Boolean read FModified;
    property SessionFileName: string read FSessionFileName;
  end;

implementation

{$R *.dfm}

uses
  System.IOUtils, System.Math, ImageDup.Session, ImageDup.Core, ImageDup.Recycle, ImageDup.Options, ImageDup.ExcelExport, ImageDup.FormAbout, ImageDup.FileMove,
  ImageDup.Settings, Winapi.ShlObj, Winapi.ActiveX, Vcl.Imaging.pngimage;

const
  crImageZoomIn = TCursor(1);
  ZoomInCursorResource = 'ZOOM_IN_CURSOR';
  FullSizeOverlayDurationMs = 3000;

resourcestring
  rsFileUnavailable = 'File is not available.';
  rsExplorerOpenFailedFmt = 'Unable to show the file in File Explorer (error 0x%.8x).';
  rsUnknown = 'unknown';
  rsImageListResourceErrorFmt = 'Unable to add resource %d (%dx%d) to the image list.';
  rsDimensionsFmt = '%d x %d';
  rsBytesFmt = '%d B';
  rsKiBNumberFormat = '0.0 KiB';
  rsMiBNumberFormat = '0.00 MiB';
  rsUnknownDpi = 'DPI unknown';
  rsSingleDpiFmt = '%.0f DPI';
  rsDoubleDpiFmt = '%.0f x %.0f DPI';
  rsNo = 'no';
  rsYes = 'yes';
  rsQualityDetailsFmt =
    'Quality: %.1f/100%sSharpness: %.3f | noise: %.3f | artifacts: %.3f%sClipping: %.3f | banding: %.3f | upscaling risk: %.3f%s' +
    'Bit depth: %d bits/channel | ICC profile: %s | chroma: %s | color mode: %s';
  rsGiBNumberFormat = '0.00 GB';
  rsMBNumberFormat = '0.00 MB';
  rsKBNumberFormat = '0.00 KB';
  rsByteCountFmt = '%d bytes';
  rsReady = 'Ready';
  rsSelectedStatusFmt = '%s | Selected: %d files, %s';
  rsAddFolderTitle = 'Add folders to the search';
  rsFolderNotFoundFmt = 'Folder does not exist: %s';
  rsFolderRequired = 'Add at least one folder.';
  rsScanInProgress = 'Search in progress - groups will appear here';
  rsStartingScanFmt = 'Starting scan with %d threads...';
  rsStoppingScan = 'Stopping; waiting for the current image to finish...';
  rsProgressImagesFmt = '%d / %d images';
  rsScanFailed = 'Scan failed';
  rsScanCancelled = 'Scan cancelled';
  rsScanCompletedWithErrors = 'Completed with errors';
  rsScanCompleted = 'Scan completed';
  rsNoGroupsFoundFmt = '%s - no groups found';
  rsGroupsFoundFmt = '%s - %d groups, %d grouped files.';
  rsScanSummaryFmt = '%s | Scanned: %d | Groups: %d | Files: %d | Errors: %d';
  rsScanProgressFmt = 'Threads: %d | Files: %d / %d | Groups: %d | Errors: %d | %s';
  rsScanProgressCalculatingFmt = 'Threads: %d | Files scanned: %d | Total: calculating | Groups: %d | Errors: %d | %s';
  rsGroupCaptionFmt = 'Group %d  (%d images)';
  rsRecycleConfirmFmt = 'Move the %d selected files to the Windows Recycle Bin?';
  rsMovingToRecycleBinFmt = 'Moving to the Recycle Bin: %s';
  rsResultsUpdatedFmt = 'Results updated - %d groups, %d files.';
  rsRevalidationAllFilesAvailable = 'Revalidation completed - all session files are still available.';
  rsRevalidationRemovedOne = 'Revalidation completed - 1 missing file removed from the session.';
  rsRevalidationRemovedFmt = 'Revalidation completed - %d missing files removed from the session.';
  rsRecycleSummaryFmt = 'In the Recycle Bin: %d | Not moved: %d';
  rsRecycleFailuresFmt = '%d files could not be moved and remain selected.%sSee Error details for the reasons.';
  rsMoveFolderDialogTitle = 'Move selected files to a folder';
  rsMoveConfirmFmt = 'Move the %d selected files to "%s" while preserving their folder structure?';
  rsMovingToFolderFmt = 'Moving to folder: %s';
  rsMoveSummaryFmt = 'Moved: %d | Not moved: %d';
  rsMoveFailuresFmt = '%d files could not be moved and remain selected.%sSee Error details for the reasons.';
  rsSessionLoadedFileFmt = 'Session loaded: %s | Scanned: %d';
  rsSessionLoadErrorFmt = 'Unable to load the session:%s%s';
  rsInitialResultsCaption = 'Similar image groups - add folders and start the search';
  rsSessionCleared = 'Session cleared.';
  rsOptionsUpdated = 'Search options updated.';
  rsExcelExportCompletedFmt = 'Excel export created: %s';
  rsExcelExportErrorFmt = 'Unable to export to Excel:%s%s';
  rsSessionSavedFmt = 'Session saved: %s';
  rsSessionSaveErrorFmt = 'Unable to save the session:%s%s';
  rsSaveChangesPromptFmt = 'Save changes to "%s" before closing?';
  rsAutoSelectionApplied = 'Automatic selection applied to all groups.';
  rsReferencesUpdated = 'The reference file has been updated in every group.';
  rsReferenceFileUpdatedFmt = 'Reference file set: %s';
  rsFolderSelectionApplied = 'Folder-based selection has been applied to the other groups.';
  rsGroupKeepsUnselectedFile = 'Each group retains at least one unselected file.';
  rsAllSelectionsCleared = 'All selections have been cleared.';
  rsDateTimeFormat = 'yyyy-mm-dd hh:nn:ss';
  rsPreviewCaptionFmt = '%s%s%s px | %s | Quality %.1f/100%s%s | %s';
  rsPreviewUnavailable = 'Preview unavailable';
  rsStopScanBeforeLoading = 'Stop the scan before loading a session.';
  rsInvalidSavedCriteria = 'The saved criteria are invalid.';
  rsSessionLoadedResultsFmt = 'Session loaded - %d groups, %d files.';
  rsSessionImagesHintFmt = '%d images scanned in this session';
  rsSessionCountUnavailable = 'Image count is unavailable in this session';
  rsSessionStatusFmt = 'Session loaded | Scanned: %d | Groups: %d | Files: %d';
  rsReadErrorsCaption = 'Read errors (first 200)';
  rsFullSizeFileSelected = 'Selected';
  rsFullSizeFileDeselected = 'Not selected';
  rsFullSizePositionFmt = 'Group %d | Photo %d of %d (%s)';
  rsFullSizeReference = 'Reference';
  rsFullSizeIdentical = 'Identical';
  rsFullSizeSimilar = 'Similar';

procedure AddPngResource(Images: TImageList; ResourceId: Integer);
var
  Stream: TResourceStream;
  Png: TPngImage;
  Bitmap: TBitmap;
  AddedIndex: Integer;
begin
  Stream := TResourceStream.CreateFromID(HInstance, ResourceId, RT_RCDATA);
  try
    Png := TPngImage.Create;
    try
      Png.LoadFromStream(Stream);
      Bitmap := TBitmap.Create;
      try
        Bitmap.Assign(Png);
        Bitmap.AlphaFormat := afDefined;
        AddedIndex := Images.Add(Bitmap, nil);
        if AddedIndex < 0 then
          raise Exception.CreateFmt(rsImageListResourceErrorFmt, [ResourceId, Bitmap.Width, Bitmap.Height]);
      finally
        Bitmap.Free;
      end;
    finally
      Png.Free;
    end;
  finally
    Stream.Free;
  end;
end;

procedure TPreviewPanel.SetSelected(Value: Boolean);
begin
  if FSelected = Value then
    Exit;
  FSelected := Value;
  if Value then
    Color := $00FFE8D8
  else
    Color := clWindow;
  Invalidate;
end;

procedure TPreviewPanel.Paint;
var
  I: Integer;
  R: TRect;
begin
  inherited;
  if not FSelected then
    Exit;
  R := ClientRect;
  for I := 0 to 4 do
  begin
    Canvas.Pen.Color := RGB(35 + I * 22, 95 + I * 20, 175 + I * 15);
    Canvas.Brush.Style := bsClear;
    Canvas.Rectangle(R);
    InflateRect(R, -1, -1);
  end;
end;

constructor TPreviewIdentityOverlay.Create(AOwner: TComponent);
begin
  inherited;
  FImageIndex := -1;
end;

procedure TPreviewIdentityOverlay.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited;
  if (Operation = opRemove) and (AComponent = FImages) then
  begin
    FImages := nil;
    FImageIndex := -1;
  end;
end;

procedure TPreviewIdentityOverlay.Paint;
var
  X, Y: Integer;
begin
  if not Assigned(FImages) or (FImageIndex < 0) or
    (FImageIndex >= FImages.Count) then
    Exit;
  X := (ClientWidth - FImages.Width) div 2;
  Y := (ClientHeight - FImages.Height) div 2;
  FImages.Draw(Canvas, X, Y, FImageIndex, True);
end;

procedure TPreviewIdentityOverlay.SetImageIndex(Value: TImageIndex);
begin
  if FImageIndex = Value then
    Exit;
  FImageIndex := Value;
  Invalidate;
end;

procedure TPreviewIdentityOverlay.SetImages(Value: TCustomImageList);
begin
  if FImages = Value then
    Exit;
  if Assigned(FImages) then
    FImages.RemoveFreeNotification(Self);
  FImages := Value;
  if Assigned(FImages) then
    FImages.FreeNotification(Self);
  Invalidate;
end;

constructor TPreviewCard.Create(Owner: TComponent; Parent: TWinControl);
begin
  inherited Create;
  Panel := TPreviewPanel.Create(Owner);
  Panel.Parent := Parent;
  Panel.BevelOuter := bvNone;
  Panel.ParentBackground := False;
  Panel.Color := clWindow;
  Panel.DoubleBuffered := True;
  Panel.Padding.Left := 6;
  Panel.Padding.Top := 6;
  Panel.Padding.Right := 6;
  Panel.Padding.Bottom := 6;

  Caption := TLabel.Create(Owner);
  Caption.Parent := Panel;
  Caption.Align := alBottom;
  Caption.AutoSize := False;
  Caption.EllipsisPosition := epPathEllipsis;
  Caption.Layout := tlCenter;
  Caption.ParentShowHint := False;
  Caption.ShowHint := True;
  Caption.WordWrap := True;
  Caption.Height := 0;
  Caption.Visible := False;

  Image := TImage.Create(Owner);
  Image.Parent := Panel;
  Image.Align := alClient;
  Image.Center := True;
  Image.Proportional := True;
  Image.Stretch := True;
  Image.ParentShowHint := False;
  Image.ShowHint := True;

  IdentityIcon := TPreviewIdentityOverlay.Create(Owner);
  IdentityIcon.Parent := Panel;
  IdentityIcon.ParentShowHint := False;
  IdentityIcon.ShowHint := True;
  IdentityIcon.Visible := False;
  IdentityIcon.BringToFront;

end;

constructor TFullSizeView.Create(AOwner: TComponent);
begin
  inherited;
  FPicture := TPicture.Create;
  FOverlayBackground := TBitmap.Create;
  FOverlayBackground.PixelFormat := pf32bit;
  FOverlayBackground.AlphaFormat := afIgnored;
  FOverlayBackground.SetSize(1, 1);
  FOverlayBackground.Canvas.Brush.Color := clBlack;
  FOverlayBackground.Canvas.FillRect(Rect(0, 0, 1, 1));
  FOverlayTimer := TTimer.Create(Self);
  FOverlayTimer.Enabled := False;
  FOverlayTimer.Interval := 100;
  FOverlayTimer.OnTimer := OverlayTimerTimer;
  Color := clBlack;
  ParentBackground := False;
  DoubleBuffered := True;
end;

destructor TFullSizeView.Destroy;
begin
  FOverlayBackground.Free;
  FPicture.Free;
  inherited;
end;

procedure TFullSizeView.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  // Paint writes the complete back buffer; erasing first causes visible flashes.
  Message.Result := 1;
end;

procedure TFullSizeView.Paint;
var
  PreviousMode: Integer;
begin
  Canvas.Brush.Color := clBlack;
  Canvas.FillRect(ClientRect);
  if not Assigned(FPicture.Graphic) or FPicture.Graphic.Empty or (FImageWidth <= 0) or (FImageHeight <= 0) then
    Exit;
  if (FImageWidth = FPicture.Width) and (FImageHeight = FPicture.Height) then
    Canvas.Draw(FImageLeft, FImageTop, FPicture.Graphic)
  else
  begin
    PreviousMode := SetStretchBltMode(Canvas.Handle, HALFTONE);
    try
      SetBrushOrgEx(Canvas.Handle, 0, 0, nil);
      Canvas.StretchDraw(Rect(FImageLeft, FImageTop, FImageLeft + FImageWidth, FImageTop + FImageHeight), FPicture.Graphic);
    finally
      SetStretchBltMode(Canvas.Handle, PreviousMode);
    end;
  end;
  PaintOverlay(FImageInfoOverlayText, True);
  PaintOverlay(FSelectionOverlayText, False);
end;

procedure TFullSizeView.PaintOverlayBackground(const R: TRect; Radius: Integer);
var
  Blend: BLENDFUNCTION;
  ClipRegion: HRGN;
  SavedDC: Integer;
begin
  ClipRegion := CreateRoundRectRgn(R.Left, R.Top, R.Right + 1, R.Bottom + 1, Radius, Radius);
  if ClipRegion = 0 then
    Exit;
  SavedDC := SaveDC(Canvas.Handle);
  if SavedDC = 0 then
  begin
    DeleteObject(ClipRegion);
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := clBlack;
    Canvas.Pen.Color := RGB(105, 105, 105);
    Canvas.RoundRect(R.Left, R.Top, R.Right, R.Bottom, Radius, Radius);
    Exit;
  end;
  try
    SelectClipRgn(Canvas.Handle, ClipRegion);
    FillChar(Blend, SizeOf(Blend), 0);
    Blend.BlendOp := AC_SRC_OVER;
    Blend.SourceConstantAlpha := 128;
    if not Winapi.Windows.AlphaBlend(Canvas.Handle, R.Left, R.Top, R.Width, R.Height, FOverlayBackground.Canvas.Handle, 0, 0, 1, 1, Blend) then
    begin
      Canvas.Brush.Style := bsSolid;
      Canvas.Brush.Color := clBlack;
      Canvas.FillRect(R);
    end;
  finally
    RestoreDC(Canvas.Handle, SavedDC);
    DeleteObject(ClipRegion);
  end;

  Canvas.Brush.Style := bsClear;
  Canvas.Pen.Color := RGB(105, 105, 105);
  Canvas.Pen.Width := 1;
  Canvas.RoundRect(R.Left, R.Top, R.Right, R.Bottom, Radius, Radius);
end;

function TFullSizeView.WrapOverlayText(const Text: string;
  MaximumWidth: Integer): string;
var
  BreakAt, Fit, HighIndex, I, J, LowIndex, Middle: Integer;
  InputLines, OutputLines: TStringList;
  Piece, Remaining: string;
begin
  InputLines := TStringList.Create;
  OutputLines := TStringList.Create;
  try
    InputLines.Text := Text;
    for I := 0 to InputLines.Count - 1 do
    begin
      Remaining := InputLines[I];
      if Remaining = '' then
      begin
        OutputLines.Add('');
        Continue;
      end;
      while Canvas.TextWidth(Remaining) > MaximumWidth do
      begin
        LowIndex := 1;
        HighIndex := Length(Remaining);
        Fit := 1;
        while LowIndex <= HighIndex do
        begin
          Middle := (LowIndex + HighIndex) div 2;
          if Canvas.TextWidth(Copy(Remaining, 1, Middle)) <= MaximumWidth then
          begin
            Fit := Middle;
            LowIndex := Middle + 1;
          end
          else
            HighIndex := Middle - 1;
        end;

        BreakAt := Fit;
        for J := Fit downto Max(1, Fit div 2) do
          if CharInSet(Remaining[J], [' ', '\', '/', '-', '_', '.']) then
          begin
            BreakAt := J;
            Break;
          end;
        Piece := TrimRight(Copy(Remaining, 1, BreakAt));
        if Piece = '' then
          Piece := Copy(Remaining, 1, BreakAt);
        OutputLines.Add(Piece);
        Remaining := TrimLeft(Copy(Remaining, BreakAt + 1, MaxInt));
      end;
      OutputLines.Add(Remaining);
    end;

    Result := '';
    for I := 0 to OutputLines.Count - 1 do
    begin
      if I > 0 then
        Result := Result + sLineBreak;
      Result := Result + OutputLines[I];
    end;
  finally
    OutputLines.Free;
    InputLines.Free;
  end;
end;

procedure TFullSizeView.PaintOverlay(const Text: string; TopLeft: Boolean);
var
  I, DrawFlags, Radius, HorizontalPadding, VerticalPadding, Margin, MaximumTextWidth, TextWidth: Integer;
  Lines: TStringList;
  DisplayText: string;
  R, TextRect: TRect;
begin
  if Text = '' then
    Exit;

  Margin := MulDiv(24, CurrentPPI, 96);
  HorizontalPadding := MulDiv(16, CurrentPPI, 96);
  VerticalPadding := MulDiv(10, CurrentPPI, 96);
  Radius := MulDiv(10, CurrentPPI, 96);
  Canvas.Font.Name := 'Segoe UI';
  Canvas.Font.Size := 12;
  Canvas.Font.Style := [fsBold];
  Canvas.Font.Color := clWhite;
  DisplayText := Text;
  if TopLeft then
  begin
    MaximumTextWidth := Max(1, Min(MulDiv(760, CurrentPPI, 96), ClientWidth - 2 * Margin - 2 * HorizontalPadding));
    DisplayText := WrapOverlayText(Text, MaximumTextWidth);
    Lines := TStringList.Create;
    try
      Lines.Text := DisplayText;
      TextWidth := 1;
      for I := 0 to Lines.Count - 1 do
        TextWidth := Max(TextWidth, Canvas.TextWidth(Lines[I]));
      TextWidth := Min(TextWidth, MaximumTextWidth);
      TextRect := Rect(0, 0, TextWidth, 0);
      DrawFlags := DT_CALCRECT or DT_NOPREFIX;
      DrawText(Canvas.Handle, PChar(DisplayText), Length(DisplayText), TextRect,
        DrawFlags);
    finally
      Lines.Free;
    end;
    R := Rect(0, 0, TextWidth + 2 * HorizontalPadding, Max(Canvas.TextHeight('Hg'), TextRect.Height) + 2 * VerticalPadding);
    OffsetRect(R, Margin, Margin)
  end
  else
  begin
    TextWidth := Min(Canvas.TextWidth(Text), Max(1, ClientWidth - 2 * Margin - 2 * HorizontalPadding));
    R := Rect(0, 0, TextWidth + 2 * HorizontalPadding, Canvas.TextHeight('Hg') + 2 * VerticalPadding);
    OffsetRect(R, (ClientWidth - R.Width) div 2, ClientHeight - Margin - R.Height);
  end;

  PaintOverlayBackground(R, Radius);
  InflateRect(R, -HorizontalPadding, -VerticalPadding);
  if TopLeft then
    DrawFlags := DT_NOPREFIX
  else
    DrawFlags := DT_SINGLELINE or DT_VCENTER or DT_END_ELLIPSIS or DT_NOPREFIX;
  DrawText(Canvas.Handle, PChar(DisplayText), Length(DisplayText), R, DrawFlags);
end;

procedure TFullSizeView.UpdateOverlayTimer;
begin
  FOverlayTimer.Enabled := FSelectionOverlayText <> '';
end;

procedure TFullSizeView.OverlayTimerTimer(Sender: TObject);
var
  Changed: Boolean;
  Tick: UInt64;
begin
  Changed := False;
  Tick := GetTickCount64;
  if (FSelectionOverlayText <> '') and (Tick >= FSelectionOverlayUntil) then
  begin
    FSelectionOverlayText := '';
    Changed := True;
  end;
  UpdateOverlayTimer;
  if Changed then
    Invalidate;
end;

procedure TFullSizeView.ShowImageInfoOverlay(const Text: string);
begin
  FImageInfoOverlayText := Text;
  Invalidate;
end;

procedure TFullSizeView.ShowSelectionOverlay(const Text: string; DurationMs: Cardinal);
begin
  FSelectionOverlayText := Text;
  if Text <> '' then
    FSelectionOverlayUntil := GetTickCount64 + DurationMs;
  UpdateOverlayTimer;
  Invalidate;
end;

procedure TFullSizeView.SetImageBounds(ALeft, ATop, AWidth, AHeight: Integer);
begin
  if (FImageLeft = ALeft) and (FImageTop = ATop) and (FImageWidth = AWidth) and (FImageHeight = AHeight) then
    Exit;
  FImageLeft := ALeft;
  FImageTop := ATop;
  FImageWidth := AWidth;
  FImageHeight := AHeight;
  Invalidate;
end;

procedure TFullSizeView.SetPosition(ALeft, ATop: Integer);
begin
  SetImageBounds(ALeft, ATop, FImageWidth, FImageHeight);
end;

destructor TPreviewCard.Destroy;
begin
  Panel.Free;
  inherited;
end;

function Dimensions(const Info: TImageInfo): string;
begin
  Result := Format(rsDimensionsFmt, [Info.Width, Info.Height]);
end;

function FileSizeText(Bytes: Int64): string;
begin
  if Bytes < 1024 then
    Result := Format(rsBytesFmt, [Bytes])
  else if Bytes < 1024 * 1024 then
    Result := FormatFloat(rsKiBNumberFormat, Bytes / 1024)
  else
    Result := FormatFloat(rsMiBNumberFormat, Bytes / (1024 * 1024));
end;

function DpiText(const Info: TImageInfo): string;
begin
  if (Info.DpiX <= 0) and (Info.DpiY <= 0) then
    Result := rsUnknownDpi
  else if (Info.DpiX > 0) and (Info.DpiY > 0) and SameValue(Info.DpiX, Info.DpiY, 0.05) then
    Result := Format(rsSingleDpiFmt, [Info.DpiX])
  else
    Result := Format(rsDoubleDpiFmt, [Info.DpiX, Info.DpiY]);
end;

function QualityDetailsText(const Member: TGroupMember): string;
var
  ProfileText: string;
begin
  if Member.Info.Quality.HasColorProfile then
    ProfileText := rsYes
  else
    ProfileText := rsNo;
  Result := Format(rsQualityDetailsFmt, [Member.QualityScore, sLineBreak, Member.Info.Quality.Sharpness, Member.Info.Quality.Noise, Member.Info.Quality.BlockArtifacts,
    sLineBreak, Member.Info.Quality.Clipping, Member.Info.Quality.Banding, Member.Info.Quality.UpscaleRisk, sLineBreak, Member.Info.Quality.BitDepth,
    ProfileText, ChromaSubsamplingText(Member.Info.Quality.ChromaSubsampling), ImageColorModeText(Member.Info.Quality.ColorMode)]);
end;

procedure TFormSession.FormCreate(Sender: TObject);
var
  ZoomCursor: HCURSOR;
begin
  FGroups := TList<TImageGroup>.Create;
  FChecked := TDictionary<string, Boolean>.Create;
  FMetricReferences := TDictionary<Integer, string>.Create;
  FErrors := TStringList.Create;
  FPreviewCards := TObjectList<TPreviewCard>.Create(True);
  FSelectedGroup := -1;
  FSelectedMember := -1;
  FFullSizeMemberIndex := -1;
  FPreviewMemberCount := 0;
  FSortColumn := -1;
  FSortAscending := True;
  SetShowSingletonGroups(False);
  SetSearchOptions(8, True);
  ZoomCursor := LoadCursor(HInstance, PChar(ZoomInCursorResource));
  if ZoomCursor = 0 then
    ZoomCursor := LoadImage(0, PChar(TPath.GetFullPath(TPath.Combine('assets', 'cursors\zoom-in.cur'))), IMAGE_CURSOR, 0, 0, LR_LOADFROMFILE or LR_DEFAULTSIZE);
  FZoomCursorAvailable := ZoomCursor <> 0;
  if FZoomCursorAvailable then
    Screen.Cursors[crImageZoomIn] := ZoomCursor;
//  FTreeImages := TImageList.Create(nil);
//  FTreeImages.ColorDepth := cd32Bit;
//  FTreeImages.DrawingStyle := dsTransparent;
//  FTreeImages.Width := 20;
//  FTreeImages.Height := 20;
//  AddPngResource(FTreeImages, TreeResourceReference);
//  AddPngResource(FTreeImages, TreeResourceIdentical);
//  AddPngResource(FTreeImages, TreeResourceDifferent);
//  ResultsTree.Images := FTreeImages;
  ResultsTree.NodeDataSize := SizeOf(TNodeData);
  InitializeStatusBar;
  PreviewPanelResize(nil);
  RefreshActionStates;
  FStatusMessage := rsReady;
  UpdateCheckedSizeStatus;
  ActionNewSession.Visible := False;
  ActionLoadSession.Visible := False;
  ActionAbout.Visible := False;
  ToolButtonNewSession.Visible := False;
  ToolButtonLooadSession.Visible := False;
  ToolButtonSaveSession.Visible := True;
  if Application.MainForm is TFormMain then
    ToolButtonSaveSession.Action := TFormMain(Application.MainForm).ActionSaveSession;
  ToolButtonSep1.Visible := False;
  ToolButtonSep2.Visible := False;
end;

procedure TFormSession.FormShow(Sender: TObject);
begin
  // The initial DPI pass can recreate a runtime image-list handle and clear
  // its contents. Restore the three identity icons after that pass.
//  if FTreeImages.Count <> 3 then
//  begin
//    FTreeImages.Clear;
//    AddPngResource(FTreeImages, TreeResourceReference);
//    AddPngResource(FTreeImages, TreeResourceIdentical);
//    AddPngResource(FTreeImages, TreeResourceDifferent);
//  end;
//  ResultsTree.Images := FTreeImages;
end;

procedure TFormSession.SetShowSingletonGroups(Value: Boolean);
begin
  FShowSingletonGroups := Value;
  ActionShowSingletonGroups.Checked := Value;
  ToolButtonShowSingletonGroups.Down := Value;
end;

procedure TFormSession.BeginLongOperation;
begin
  Inc(FLongOperationDepth);
  if FLongOperationDepth = 1 then
  begin
    FPreviousCursor := Screen.Cursor;
    Screen.Cursor := crHourGlass;
  end;
end;

procedure TFormSession.EndLongOperation;
begin
  if FLongOperationDepth <= 0 then
    Exit;
  Dec(FLongOperationDepth);
  if FLongOperationDepth = 0 then
    Screen.Cursor := FPreviousCursor;
end;

function TFormSession.CheckedFileBytes: Int64;
var
  G, M: Integer;
  IsChecked: Boolean;
begin
  Result := 0;
  if not Assigned(FGroups) or not Assigned(FChecked) then
    Exit;
  for G := 0 to FGroups.Count - 1 do
    for M := 0 to High(FGroups[G].Members) do
    begin
      IsChecked := False;
      if FChecked.TryGetValue(FGroups[G].Members[M].Info.FileName, IsChecked) and IsChecked then
        Inc(Result, FGroups[G].Members[M].Info.Bytes);
    end;
end;

function TFormSession.CheckedFileCount: Integer;
var
  G, M: Integer;
  IsChecked: Boolean;
begin
  Result := 0;
  if not Assigned(FGroups) or not Assigned(FChecked) then
    Exit;
  for G := 0 to FGroups.Count - 1 do
    for M := 0 to High(FGroups[G].Members) do
    begin
      IsChecked := False;
      if FChecked.TryGetValue(FGroups[G].Members[M].Info.FileName, IsChecked) and IsChecked then
        Inc(Result);
    end;
end;

procedure TFormSession.UpdateCheckedSizeStatus;
var
  Bytes: Int64;
  SizeText: string;
begin
  Bytes := CheckedFileBytes;
  if Bytes >= Int64(1024) * 1024 * 1024 then
    SizeText := FormatFloat(rsGiBNumberFormat, Bytes / (Int64(1024) * 1024 * 1024))
  else if Bytes >= Int64(1024) * 1024 then
    SizeText := FormatFloat(rsMBNumberFormat, Bytes / (Int64(1024) * 1024))
  else if Bytes >= 1024 then
    SizeText := FormatFloat(rsKBNumberFormat, Bytes / 1024)
  else
    SizeText := Format(rsByteCountFmt, [Bytes]);
  if Assigned(StatusBar) and (StatusBar.Panels.Count > 0) then
    StatusBar.Panels[0].Text := Format(rsSelectedStatusFmt, [FStatusMessage, CheckedFileCount, SizeText]);
end;

procedure TFormSession.SetStatusMessage(const Value: string);
begin
  FStatusMessage := Value;
  UpdateCheckedSizeStatus;
end;

procedure TFormSession.ShowApplicationHint(const Value: string);
begin
  if not Assigned(StatusBar) or (StatusBar.Panels.Count = 0) then
    Exit;
  if Value <> '' then
    StatusBar.Panels[0].Text := Value
  else
    UpdateCheckedSizeStatus;
end;

procedure TFormSession.SetModified(Value: Boolean);
begin
  FModified := Value;
end;

procedure TFormSession.InitializeStatusBar;
var
  Panel: TStatusPanel;
begin
  StatusBar.Panels.Clear;

  Panel := StatusBar.Panels.Add;
  Panel.Width := MulDiv(400, CurrentPPI, 96);
  Panel.Text := rsReady;

  Panel := StatusBar.Panels.Add;
  Panel.Width := MulDiv(280, CurrentPPI, 96);
  Panel.Style := psOwnerDraw;

  StatusProgress := TProgressBar.Create(Self);
  StatusProgress.Parent := StatusBar;
  StatusProgress.Min := 0;
  StatusProgress.Max := 100;
  StatusProgress.Position := 0;
  StatusProgress.Smooth := True;
  StatusProgress.ParentShowHint := False;
  StatusProgress.ShowHint := True;
  StatusProgress.Visible := False;
  UpdateStatusBarLayout;
end;

procedure TFormSession.SetProgressVisible(Value: Boolean);
begin
  if not Assigned(StatusProgress) then
    Exit;
  StatusProgress.Visible := Value;
  UpdateStatusBarLayout;
end;

procedure TFormSession.UpdateStatusBarLayout;
var
  R: TRect;
  ProgressWidth, MinTextWidth, Padding, TotalWidth: Integer;
begin
  if not Assigned(StatusBar) or not Assigned(StatusProgress) or (StatusBar.Panels.Count < 2) or not StatusBar.HandleAllocated then
    Exit;

  TotalWidth := StatusBar.ClientWidth;
  if StatusProgress.Visible then
  begin
    MinTextWidth := MulDiv(240, CurrentPPI, 96);
    ProgressWidth := MulDiv(280, CurrentPPI, 96);
    if TotalWidth < MinTextWidth + ProgressWidth then
      ProgressWidth := Max(MulDiv(120, CurrentPPI, 96), TotalWidth div 3);
  end
  else
    ProgressWidth := 0;

  StatusBar.Panels[0].Width := Max(0, TotalWidth - ProgressWidth);
  StatusBar.Panels[1].Width := ProgressWidth;

  if not StatusProgress.Visible or (StatusBar.Perform(SB_GETRECT, 1, LPARAM(@R)) = 0) then
    Exit;
  Padding := Max(1, MulDiv(2, CurrentPPI, 96));
  InflateRect(R, -Padding, -Padding);
  StatusProgress.BoundsRect := R;
end;

procedure TFormSession.FormDestroy(Sender: TObject);
begin
  PollTimer.Enabled := False;
  if Assigned(FWorker) then
  begin
    FWorker.Terminate;
    FWorker.Free
  end;
  CloseFullSize(False);
  ResultsTree.Images := nil;
//  FTreeImages.Free;
  FPreviewCards.Free;
  FErrors.Free;
  FChecked.Free;
  FMetricReferences.Free;
  FGroups.Free;
end;

procedure TFormSession.FormResize(Sender: TObject);
var
  Available: Integer;
begin
  UpdateStatusBarLayout;
  if not Assigned(PreviewPanel) or not Assigned(SetupPanel) or not Assigned(StatusBar) or not Assigned(PreviewSplitter) then
    Exit;
  Available := ClientHeight - SetupPanel.Height - StatusBar.Height - PreviewSplitter.Height - MulDiv(150, CurrentPPI, 96);
  PreviewPanel.Height := Min(PreviewPanel.Height, Max(PreviewPanel.Constraints.MinHeight, Available));
end;

function TFormSession.HasSearchRoots: Boolean;
var
  Path: string;
begin
  Result := False;
  if not Assigned(PathsMemo) then
    Exit;
  for Path in PathsMemo.Lines do
    if Trim(Path) <> '' then
      Exit(True);
end;

function TFormSession.HasSessionContent: Boolean;
begin
  Result := HasSearchRoots or (FScannedFileCount > 0) or (Assigned(FGroups) and (FGroups.Count > 0)) or (Assigned(FErrors) and (FErrors.Count > 0)) or
    HasCheckedFiles;
end;

function TFormSession.GroupIsVisible(const Group: TImageGroup): Boolean;
begin
  Result := FShowSingletonGroups or (Length(Group.Members) > 1);
end;

function TFormSession.VisibleGroupOrdinal(GroupIndex: Integer): Integer;
var
  I: Integer;
begin
  Result := 0;
  if not Assigned(FGroups) then
    Exit;
  for I := 0 to Min(GroupIndex, FGroups.Count - 1) do
    if GroupIsVisible(FGroups[I]) then
      Inc(Result);
end;

function TFormSession.VisibleGroupCount: Integer;
var
  Group: TImageGroup;
begin
  Result := 0;
  if not Assigned(FGroups) then
    Exit;
  for Group in FGroups do
    if GroupIsVisible(Group) then
      Inc(Result);
end;

function TFormSession.VisibleFileCount: Integer;
var
  Group: TImageGroup;
begin
  Result := 0;
  if not Assigned(FGroups) then
    Exit;
  for Group in FGroups do
    if GroupIsVisible(Group) then
      Inc(Result, Length(Group.Members));
end;

procedure TFormSession.UpdateResultsCaption;
begin
  ResultsLabel.Caption := Format(rsResultsUpdatedFmt, [VisibleGroupCount, VisibleFileCount]);
end;

procedure TFormSession.RefreshActionStates;
var
  Busy, CanStop, HasErrors, HasGroups, HasSelection, HasRoots, ContextValid, ContextIsReference: Boolean;
  ContextGroup, ContextMember: Integer;
begin
  Busy := Assigned(FWorker) or FDeleting;
  HasRoots := HasSearchRoots;
  HasGroups := Assigned(FGroups) and (FGroups.Count > 0);
  HasSelection := HasCheckedFiles;
  HasErrors := Assigned(FErrors) and (FErrors.Count > 0);
  CanStop := Assigned(FWorker) and (not FDeleting) and (not FStopping);
  ContextValid := ResolveSelectionContext(ContextGroup, ContextMember);
  ContextIsReference := ContextValid and FGroups[ContextGroup].Members[ContextMember].IsReference;

  PathsMemo.Enabled := not Busy;

  ActionBrowse.Enabled := not Busy;
  ActionOptions.Enabled := not Busy;
  ActionExportExcel.Enabled := (not Busy) and HasGroups;
  ActionAbout.Enabled := not FDeleting;
  ActionStartScan.Enabled := (not Busy) and HasRoots;
  ActionStopScan.Enabled := CanStop;
  ToolButtonStartSearch.Visible := not Assigned(FWorker);
  ToolButtonStopSearch.Visible := Assigned(FWorker);
  ActionLoadSession.Enabled := not Busy;
  ActionNewSession.Enabled := not Busy;
  ActionShowErrors.Visible := HasErrors;
  ActionShowErrors.Enabled := (not Busy) and HasErrors;
  ToolButtonErrorDetails.Visible := HasErrors;
  ToolButtonSelectionOptions.Enabled := (not Busy) and HasGroups;
  ToolButtonSelectAction.Enabled := (not Busy) and HasSelection;
  ActionDeleteSelected.Enabled := (not Busy) and HasSelection;
  ActionMoveSelected.Enabled := (not Busy) and HasSelection;
  ActionRevalidateFiles.Enabled := (not Busy) and HasGroups;
  ActionShowSingletonGroups.Enabled := (not Busy) and HasGroups;
  SetShowSingletonGroups(FShowSingletonGroups);

  ActionSetCurrentAsReference.Visible := ContextValid;
  ActionSetCurrentAsReference.Enabled := (not Busy) and ContextValid and not ContextIsReference;
  ActionNewSessionFromFolder.Visible := ContextValid;
  ActionNewSessionFromFolder.Enabled := False;
  if ContextValid and not FDeleting and (Application.MainForm is TFormMain) then
    ActionNewSessionFromFolder.Enabled := DirectoryExists(ExtractFilePath(FGroups[ContextGroup].Members[ContextMember].Info.FileName));
  NewSessionFromFolderItem.Visible := ContextValid;
  ActionOpenInExplorer.Visible := ContextValid;
  ActionOpenInExplorer.Enabled := (not Busy) and ContextValid and FileExists(FGroups[ContextGroup].Members[ContextMember].Info.FileName);
  SetCurrentAsReferenceItem.Visible := ContextValid;
  OpenInExplorerItem.Visible := ContextValid;
  ContextReferenceSeparatorItem.Visible := ContextValid;
  ActionReferenceHighestQuality.Enabled := (not Busy) and HasGroups;
  ActionReferenceHighestResolution.Enabled := (not Busy) and HasGroups;
  ActionReferenceLargestFile.Enabled := (not Busy) and HasGroups;
  ActionReferenceNewest.Enabled := (not Busy) and HasGroups;
  ActionReferenceLowestQuality.Enabled := (not Busy) and HasGroups;
  ActionReferenceLowestResolution.Enabled := (not Busy) and HasGroups;
  ActionReferenceSmallestFile.Enabled := (not Busy) and HasGroups;
  ActionReferenceOldest.Enabled := (not Busy) and HasGroups;
  ActionSelectAllExceptReference.Enabled := (not Busy) and HasGroups;
  ActionSelectIdenticalToReference.Enabled := (not Busy) and HasGroups;
  ActionSelectDifferentFromReference.Enabled := (not Busy) and HasGroups;
  ActionSelectOtherGroupsSameFolder.Visible := SelectionContextValid;
  ActionSelectOtherGroupsDifferentFolder.Visible := SelectionContextValid;
  ActionSelectOtherGroupsSameFolder.Enabled := (not Busy) and SelectionContextValid;
  ActionSelectOtherGroupsDifferentFolder.Enabled := (not Busy) and SelectionContextValid;
  ContextSelectionSeparatorItem.Visible := SelectionContextValid;
  ActionEnsureUnselected.Enabled := (not Busy) and HasGroups and HasSelection;
  ActionClearSelections.Enabled := (not Busy) and HasSelection;
end;

function TFormSession.HasCheckedFiles: Boolean;
var
  Pair: TPair<string, Boolean>;
begin
  Result := False;
  if not Assigned(FChecked) then
    Exit;
  for Pair in FChecked do
    if Pair.Value then
      Exit(True);
end;

procedure TFormSession.SetSearchOptions(AQuality: Integer; ARecursive: Boolean);
var
  NewQuality: Integer;
  Changed: Boolean;
begin
  NewQuality := EnsureRange(AQuality, MinComparisonQuality, MaxComparisonQuality);
  Changed := (FComparisonQuality <> NewQuality) or (FRecursiveSearch <> ARecursive);
  FComparisonQuality := NewQuality;
  FRecursiveSearch := ARecursive;
  if Changed then
    SetModified(True);
end;

procedure TFormSession.ActionOptionsExecute(Sender: TObject);
var
  Quality: Integer;
  Recursive: Boolean;
begin
  Quality := FComparisonQuality;
  Recursive := FRecursiveSearch;
  if TOptionsForm.Execute(Self, Quality, Recursive) then
  begin
    SetSearchOptions(Quality, Recursive);
    SetStatusMessage(rsOptionsUpdated);
  end;
end;

procedure TFormSession.ActionRevalidateFilesExecute(Sender: TObject);
var
  MissingFiles: TList<string>;
  KnownMissing: TDictionary<string, Boolean>;
  Group: TImageGroup;
  Member: TGroupMember;
begin
  if Assigned(FWorker) or FDeleting or not Assigned(FGroups) then
    Exit;
  MissingFiles := TList<string>.Create;
  KnownMissing := TDictionary<string, Boolean>.Create;
  BeginLongOperation;
  FDeleting := True;
  ResultsTree.Enabled := False;
  CloseFullSize(False);
  RefreshActionStates;
  try
    CaptureChecks;
    for Group in FGroups do
      for Member in Group.Members do
        if not FileExists(Member.Info.FileName) and not KnownMissing.ContainsKey(Member.Info.FileName) then
        begin
          KnownMissing.Add(Member.Info.FileName, True);
          MissingFiles.Add(Member.Info.FileName);
        end;
    if MissingFiles.Count = 0 then
      SetStatusMessage(rsRevalidationAllFilesAvailable)
    else
    begin
      RemoveFilesFromSession(MissingFiles.ToArray);
      UpdateResultsCaption;
      if MissingFiles.Count = 1 then
        SetStatusMessage(rsRevalidationRemovedOne)
      else
        SetStatusMessage(Format(rsRevalidationRemovedFmt, [MissingFiles.Count]));
    end;
  finally
    try
      ResultsTree.Enabled := True;
      FDeleting := False;
      KnownMissing.Free;
      MissingFiles.Free;
      RefreshActionStates;
    finally
      EndLongOperation;
    end;
  end;
end;

procedure TFormSession.ActionShowSingletonGroupsExecute(Sender: TObject);
var
  Node, TargetNode: PVirtualNode;
  Data: PNodeData;
  CurrentKind: TNodeKind;
  CurrentGroup, CurrentMember, TargetGroup, TargetGroupId: Integer;
  Offset, Candidate, TargetMember: Integer;
  TargetFile: string;
begin
  if Assigned(FWorker) or FDeleting then
    Exit;

  BeginLongOperation;
  try
    CurrentGroup := -1;
    CurrentMember := -1;
    CurrentKind := nkGroup;
    Node := ResultsTree.FocusedNode;
    if Assigned(Node) then
    begin
      Data := ResultsTree.GetNodeData(Node);
      if Assigned(Data) and (Data.GroupIndex >= 0) and (Data.GroupIndex < FGroups.Count) then
      begin
        CurrentKind := Data.Kind;
        CurrentGroup := Data.GroupIndex;
        CurrentMember := Data.MemberIndex;
      end;
    end;

    // tbsTextButton does not own a check state: the session flag is the
    // source of truth and Down is its visual representation.
    SetShowSingletonGroups(not FShowSingletonGroups);
    TargetGroup := -1;
    if (CurrentGroup >= 0) and GroupIsVisible(FGroups[CurrentGroup]) then
      TargetGroup := CurrentGroup
    else if CurrentGroup >= 0 then
      for Offset := 1 to FGroups.Count do
      begin
        Candidate := CurrentGroup + Offset;
        if (Candidate < FGroups.Count) and GroupIsVisible(FGroups[Candidate]) then
        begin
          TargetGroup := Candidate;
          Break;
        end;
        Candidate := CurrentGroup - Offset;
        if (Candidate >= 0) and GroupIsVisible(FGroups[Candidate]) then
        begin
          TargetGroup := Candidate;
          Break;
        end;
      end;

    TargetFile := '';
    TargetGroupId := -1;
    if TargetGroup >= 0 then
    begin
      TargetGroupId := FGroups[TargetGroup].Id;
      if CurrentKind = nkFile then
      begin
        TargetMember := EnsureRange(CurrentMember, 0, High(FGroups[TargetGroup].Members));
        TargetFile := FGroups[TargetGroup].Members[TargetMember].Info.FileName;
      end;
    end;

    if FSortColumn = 0 then
      SortGroupsBySize(FSortAscending)
    else if FSortColumn > 0 then
      SortMembers(FSortColumn, FSortAscending);
    ClearPreviews;
    BuildTree(True, TargetFile);

    if (TargetGroupId >= 0) and (CurrentKind = nkGroup) then
    begin
      TargetNode := nil;
      Node := ResultsTree.GetFirst;
      while Assigned(Node) do
      begin
        Data := ResultsTree.GetNodeData(Node);
        if Assigned(Data) and (Data.Kind = nkGroup) and (Data.GroupIndex >= 0) and (Data.GroupIndex < FGroups.Count) and (FGroups[Data.GroupIndex].Id =
          TargetGroupId) then
        begin
          TargetNode := Node;
          Break;
        end;
        Node := ResultsTree.GetNext(Node);
      end;
      if Assigned(TargetNode) then
      begin
        ResultsTree.ClearSelection;
        ResultsTree.FocusedNode := TargetNode;
        ResultsTree.Selected[TargetNode] := True;
        ResultsTree.ScrollIntoView(TargetNode, False);
      end;
    end
    else if TargetGroupId < 0 then
    begin
      ResultsTree.ClearSelection;
      ResultsTree.FocusedNode := nil;
    end;

    if Assigned(ResultsTree.FocusedNode) then
      ShowNode(ResultsTree.FocusedNode)
    else
    begin
      FSelectedGroup := -1;
      FSelectedMember := -1;
    end;
    UpdateResultsCaption;
    SetModified(True);
  finally
    EndLongOperation;
  end;
end;

procedure TFormSession.ExportResultsToFile(const FileName: string);
begin
  CaptureChecks;
  ExportGroupsToXlsx(FileName, FGroups.ToArray, FChecked);
end;

procedure TFormSession.ActionExportExcelExecute(Sender: TObject);
begin
  if not ExportExcelDialog.Execute(Handle) then
    Exit;
  BeginLongOperation;
  try
    try
      ExportResultsToFile(ExportExcelDialog.FileName);
      SetStatusMessage(Format(rsExcelExportCompletedFmt, [ExportExcelDialog.FileName]));
    except
      on E: Exception do
        MessageDlg(Format(rsExcelExportErrorFmt, [sLineBreak, E.Message]), mtError, [mbOK], 0);
    end;
  finally
    EndLongOperation;
  end;
end;

procedure TFormSession.ActionAboutExecute(Sender: TObject);
begin
  TFormAbout.Execute(Self);
end;

procedure TFormSession.ActionBrowseExecute(Sender: TObject);
var
  Dialog: TFileOpenDialog;
  Path, ExistingPath, NormalizedPath: string;
  AlreadyPresent: Boolean;

  function NormalizeFolder(const Value: string): string;
  var
    Root: string;
  begin
    Result := TPath.GetFullPath(Trim(Value));
    Root := TPath.GetPathRoot(Result);
    if not SameText(Result, Root) then
      Result := ExcludeTrailingPathDelimiter(Result);
  end;

begin
  Dialog := TFileOpenDialog.Create(Self);
  try
    Dialog.Title := rsAddFolderTitle;
    Dialog.Options := [fdoPickFolders, fdoAllowMultiSelect, fdoPathMustExist, fdoForceFileSystem];
    if Dialog.Execute(Handle) then
    begin
      PathsMemo.Lines.BeginUpdate;
      try
        for Path in Dialog.Files do
        begin
          NormalizedPath := NormalizeFolder(Path);
          AlreadyPresent := False;
          for ExistingPath in PathsMemo.Lines do
            if (Trim(ExistingPath) <> '') and SameText(NormalizeFolder(ExistingPath), NormalizedPath) then
            begin
              AlreadyPresent := True;
              Break;
            end;
          if not AlreadyPresent then
            PathsMemo.Lines.Add(NormalizedPath);
        end;
      finally
        PathsMemo.Lines.EndUpdate;
      end;
      RefreshActionStates;
    end;
  finally
    Dialog.Free;
  end;
end;

procedure TFormSession.PathsMemoChange(Sender: TObject);
begin
  SetModified(True);
  RefreshActionStates;
end;

procedure TFormSession.ActionStartScanExecute(Sender: TObject);
var
  Roots: TList<string>;
  Path, Root: string;
  ThreadCount: Integer;
  Thresholds: TComparisonThresholds;
begin
  if Assigned(FWorker) then
    Exit;
  Roots := TList<string>.Create;
  try
    try
      for Path in PathsMemo.Lines do
        if Trim(Path) <> '' then
        begin
          Root := TPath.GetFullPath(Trim(Path));
          if not DirectoryExists(Root) then
            raise EArgumentException.CreateFmt(rsFolderNotFoundFmt, [Root]);
          Roots.Add(Root);
        end;
      if Roots.Count = 0 then
        raise EArgumentException.Create(rsFolderRequired);
      Thresholds := ComparisonQualityToThresholds(FComparisonQuality);
      ThreadCount := LoadApplicationThreadCount;
      FWorker := TImageScan.Create(Roots.ToArray, FRecursiveSearch, Thresholds, ThreadCount);
    except
      on E: Exception do
      begin
        MessageDlg(E.Message, mtError, [mbOK], 0);
        Exit
      end;
    end;
    SetModified(True);
    FGroups.Clear;
    FMetricReferences.Clear;
    FScannedFileCount := 0;
    FChecked.Clear;
    FErrors.Clear;
    ResultsTree.Clear;
    FSelectedGroup := -1;
    FSelectedMember := -1;
    ClearPreviews;
    ResultsLabel.Caption := rsScanInProgress;
    SetStatusMessage(Format(rsStartingScanFmt, [ThreadCount]));
    StatusProgress.Style := pbstMarquee;
    StatusProgress.Position := 0;
    SetProgressVisible(True);
    RefreshActionStates;
    FWorker.Start;
    PollTimer.Enabled := True;
  finally
    Roots.Free;
  end;
end;

procedure TFormSession.ActionStopScanExecute(Sender: TObject);
begin
  if Assigned(FWorker) and not FStopping then
  begin
    FStopping := True;
    FWorker.Terminate;
    RefreshActionStates;
    SetStatusMessage(rsStoppingScan);
  end;
end;

procedure TFormSession.CaptureChecks;
var
  Node: PVirtualNode;
  Data: PNodeData;
begin
  if FUpdatingTree then
    Exit;
  Node := ResultsTree.GetFirst;
  while Assigned(Node) do
  begin
    Data := ResultsTree.GetNodeData(Node);
    if Assigned(Data) and (Data.Kind = nkFile) and (Data.GroupIndex < FGroups.Count) and (Data.MemberIndex < Length(FGroups[Data.GroupIndex].Members)) then
      FChecked.AddOrSetValue(FGroups[Data.GroupIndex].Members[Data.MemberIndex].Info.FileName, ResultsTree.CheckState[Node] = csCheckedNormal);
    Node := ResultsTree.GetNext(Node);
  end;
end;

function TFormSession.FocusedFileName: string;
var
  Data: PNodeData;
begin
  Result := '';
  if not Assigned(ResultsTree.FocusedNode) then
    Exit;
  Data := ResultsTree.GetNodeData(ResultsTree.FocusedNode);
  if Assigned(Data) and (Data.Kind = nkFile) and (Data.GroupIndex >= 0) and (Data.GroupIndex < FGroups.Count) and (Data.MemberIndex >= 0) and (Data.MemberIndex
    < Length(FGroups[Data.GroupIndex].Members)) then
    Result := FGroups[Data.GroupIndex].Members[Data.MemberIndex].Info.FileName;
end;

procedure TFormSession.BuildTree(CaptureCurrent: Boolean; const FocusFileOverride: string);
var
  G, M: Integer;
  GroupNode, FileNode, FocusNode: PVirtualNode;
  Data: PNodeData;
  FocusFile: string;
  IsChecked: Boolean;
begin
  FocusFile := FocusFileOverride;
  if FocusFile = '' then
    FocusFile := FocusedFileName;
  if CaptureCurrent then
    CaptureChecks;
  FUpdatingTree := True;
  ResultsTree.BeginUpdate;
  try
    ResultsTree.Clear;
    FocusNode := nil;
    for G := 0 to FGroups.Count - 1 do
    begin
      if not GroupIsVisible(FGroups[G]) then
        Continue;
      GroupNode := ResultsTree.AddChild(nil);
      Data := ResultsTree.GetNodeData(GroupNode);
      Data.Kind := nkGroup;
      Data.GroupIndex := G;
      Data.MemberIndex := -1;
      ResultsTree.CheckType[GroupNode] := ctNone;
      for M := 0 to High(FGroups[G].Members) do
      begin
        FileNode := ResultsTree.AddChild(GroupNode);
        Data := ResultsTree.GetNodeData(FileNode);
        Data.Kind := nkFile;
        Data.GroupIndex := G;
        Data.MemberIndex := M;
        ResultsTree.CheckType[FileNode] := ctCheckBox;
        IsChecked := False;
        FChecked.TryGetValue(FGroups[G].Members[M].Info.FileName, IsChecked);
        if IsChecked then
          ResultsTree.CheckState[FileNode] := csCheckedNormal
        else
          ResultsTree.CheckState[FileNode] := csUncheckedNormal;
        if (FocusFile <> '') and SameText(FocusFile, FGroups[G].Members[M].Info.FileName) then
          FocusNode := FileNode;
        if FocusNode = nil then
          FocusNode := FileNode;
      end;
      ResultsTree.Expanded[GroupNode] := True;
    end;
    if Assigned(FocusNode) then
    begin
      ResultsTree.FocusedNode := FocusNode;
      ResultsTree.Selected[FocusNode] := True;
    end;
  finally
    ResultsTree.EndUpdate;
    FUpdatingTree := False;
  end;
  RefreshActionStates;
  UpdateCheckedSizeStatus;
end;

procedure TFormSession.PollTimerTimer(Sender: TObject);
var
  Update: TScanUpdate;
  Group: TImageGroup;
  I, Found: Integer;
  Phase, FocusFile: string;
  TreeChanged, OldVisible, NewVisible: Boolean;
begin
  if not Assigned(FWorker) then
    Exit;
  Update := FWorker.Drain;
  FScannedFileCount := Update.Scanned;
  if Update.TotalImages > 0 then
  begin
    StatusProgress.Style := pbstNormal;
    StatusProgress.Max := Update.TotalImages;
    StatusProgress.Position := Min(Update.Scanned, Update.TotalImages);
    StatusProgress.Hint := Format(rsProgressImagesFmt, [Update.Scanned, Update.TotalImages]);
  end;
  FErrors.AddStrings(Update.Errors);
  RefreshActionStates;
  if Length(Update.Groups) > 0 then
  begin
    FocusFile := FocusedFileName;
    CaptureChecks;
    TreeChanged := FShowSingletonGroups;
    for Group in Update.Groups do
    begin
      Found := -1;
      for I := 0 to FGroups.Count - 1 do
        if FGroups[I].Id = Group.Id then
        begin
          Found := I;
          Break
        end;
      if Found < 0 then
      begin
        FGroups.Add(Group);
        TreeChanged := TreeChanged or (Length(Group.Members) > 1);
      end
      else
      begin
        OldVisible := Length(FGroups[Found].Members) > 1;
        NewVisible := Length(Group.Members) > 1;
        FGroups[Found] := Group;
        TreeChanged := TreeChanged or OldVisible or NewVisible;
      end;
    end;
    if TreeChanged then
    begin
      if FSortColumn = 0 then
        SortGroupsBySize(FSortAscending)
      else if FSortColumn > 0 then
        SortMembers(FSortColumn, FSortAscending);
      BuildTree(False, FocusFile);
    end;
  end;
  if Update.Done then
  begin
    PollTimer.Enabled := False;
    FreeAndNil(FWorker);
    RefreshActionStates;
    StatusProgress.Style := pbstNormal;
    SetProgressVisible(False);
    if (Update.FatalError = '') and not Update.Cancelled then
    begin
      if Update.TotalImages > 0 then
      begin
        StatusProgress.Max := Update.TotalImages;
        StatusProgress.Position := Update.TotalImages;
      end
      else
      begin
        StatusProgress.Max := 100;
        StatusProgress.Position := 100;
      end;
    end;
    if Update.FatalError <> '' then
      Phase := rsScanFailed
    else if Update.Cancelled then
      Phase := rsScanCancelled
    else if Update.ErrorCount > 0 then
      Phase := rsScanCompletedWithErrors
    else
      Phase := rsScanCompleted;
    if VisibleGroupCount = 0 then
      ResultsLabel.Caption := Format(rsNoGroupsFoundFmt, [Phase])
    else
      ResultsLabel.Caption := Format(rsGroupsFoundFmt, [Phase, VisibleGroupCount, VisibleFileCount]);
    SetStatusMessage(Format(rsScanSummaryFmt, [Phase, Update.Scanned, VisibleGroupCount, VisibleFileCount, Update.ErrorCount]));
    if not FClosePending and Assigned(ResultsTree.FocusedNode) then
      ShowNode(ResultsTree.FocusedNode);
    if FClosePending then
      Close;
  end
  else if ActionStopScan.Enabled then
  begin
    if Update.TotalImages > 0 then
      SetStatusMessage(Format(rsScanProgressFmt, [FWorker.ThreadCount, Update.Scanned, Update.TotalImages, VisibleGroupCount, Update.ErrorCount, Update.CurrentFile]))
    else
      SetStatusMessage(Format(rsScanProgressCalculatingFmt, [FWorker.ThreadCount, Update.Scanned, VisibleGroupCount, Update.ErrorCount, Update.CurrentFile]));
  end;
end;

procedure TFormSession.ResultsTreeGetText(Sender: TBaseVirtualTree; Node: PVirtualNode; Column: TColumnIndex; TextType: TVSTTextType; var CellText: string);
var
  Data: PNodeData;
  G: TImageGroup;
  M: TGroupMember;
begin
  CellText := '';
  Data := Sender.GetNodeData(Node);
  if not Assigned(Data) or (Data.GroupIndex < 0) or (Data.GroupIndex >= FGroups.Count) then
    Exit;
  G := FGroups[Data.GroupIndex];
  if Data.Kind = nkGroup then
  begin
    if Column = 0 then
      CellText := Format(rsGroupCaptionFmt, [VisibleGroupOrdinal(Data.GroupIndex), Length(G.Members)]);
    Exit;
  end;
  if (Data.MemberIndex < 0) or (Data.MemberIndex >= Length(G.Members)) then
    Exit;
  M := G.Members[Data.MemberIndex];
  case Column of
    0:
      CellText := M.Info.FileName;
    1:
      CellText := Dimensions(M.Info);
    2:
      CellText := FormatFloat('#,##0', M.Info.Bytes);

    3:
      CellText := FormatDateTime(rsDateTimeFormat, M.Info.Modified);
    4:
      CellText := FormatFloat('0.0', M.QualityScore);
  end;
end;

procedure TFormSession.ResultsTreeGetImageIndex(Sender: TBaseVirtualTree; Node: PVirtualNode; Kind: TVTImageKind; Column: TColumnIndex; var Ghosted: Boolean;
  var ImageIndex: System.UITypes.TImageIndex);
var
  Data: PNodeData;
begin
  ImageIndex := -1;
  Ghosted := False;
  if (Column <> 0) or not (Kind in [ikNormal, ikSelected]) or not Assigned(ResultsTree.Images) then
    Exit;
  Data := Sender.GetNodeData(Node);
  if not Assigned(Data) or (Data.Kind <> nkFile) or (Data.GroupIndex < 0) or (Data.GroupIndex >= FGroups.Count) or (Data.MemberIndex < 0) or (Data.MemberIndex
    >= Length(FGroups[Data.GroupIndex].Members)) then
    Exit;
  ImageIndex := ResultsTree.Images.GetIndexByName(
    MemberIdentityImageName(Data.GroupIndex, Data.MemberIndex));
end;

procedure TFormSession.SortGroupsBySize(Ascending: Boolean);
var
  I, J: Integer;
  Item: TImageGroup;
  Move: Boolean;
begin
  for I := 1 to FGroups.Count - 1 do
  begin
    Item := FGroups[I];
    J := I - 1;
    repeat
      if J < 0 then
        Break;
      if Ascending then
        Move := Length(FGroups[J].Members) > Length(Item.Members)
      else
        Move := Length(FGroups[J].Members) < Length(Item.Members);
      if not Move then
        Break;
      FGroups[J + 1] := FGroups[J];
      Dec(J);
    until False;
    FGroups[J + 1] := Item;
  end;
end;

procedure TFormSession.SortMembers(Column: Integer; Ascending: Boolean);
var
  G, I, J, Comparison: Integer;
  Item: TGroupMember;
  Group: TImageGroup;
  LeftPixels, RightPixels: Int64;
begin
  for G := 0 to FGroups.Count - 1 do
  begin
    Group := FGroups[G];
    for I := 1 to High(Group.Members) do
    begin
      Item := Group.Members[I];
      J := I - 1;
      while J >= 0 do
      begin
        Comparison := 0;
        case Column of
          1:
            begin
              LeftPixels := Int64(Group.Members[J].Info.Width) * Group.Members[J].Info.Height;
              RightPixels := Int64(Item.Info.Width) * Item.Info.Height;
              if LeftPixels < RightPixels then
                Comparison := -1
              else if LeftPixels > RightPixels then
                Comparison := 1;
            end;
          2:
            if Group.Members[J].Info.Bytes < Item.Info.Bytes then
              Comparison := -1
            else if Group.Members[J].Info.Bytes > Item.Info.Bytes then
              Comparison := 1;
          3:
            if Group.Members[J].Info.Modified < Item.Info.Modified then
              Comparison := -1
            else if Group.Members[J].Info.Modified > Item.Info.Modified then
              Comparison := 1;
          4:
            if Group.Members[J].QualityScore < Item.QualityScore then
              Comparison := -1
            else if Group.Members[J].QualityScore > Item.QualityScore then
              Comparison := 1;
        end;
        if (Ascending and (Comparison <= 0)) or ((not Ascending) and (Comparison >= 0)) then
          Break;
        Group.Members[J + 1] := Group.Members[J];
        Dec(J);
      end;
      Group.Members[J + 1] := Item;
    end;
    FGroups[G] := Group;
  end;
end;

procedure TFormSession.ResultsTreeHeaderClick(Sender: TVTHeader; const HitInfo: TVTHeaderHitInfo);
var
  FocusFile: string;
begin
  if (HitInfo.Column < 0) or (HitInfo.Column >= ResultsTree.Header.Columns.Count) then
    Exit;
  BeginLongOperation;
  try
    FocusFile := FocusedFileName;
    CaptureChecks;
    if FSortColumn = HitInfo.Column then
      FSortAscending := not FSortAscending
    else
    begin
      FSortColumn := HitInfo.Column;
      FSortAscending := True;
    end;
    ResultsTree.Header.SortColumn := FSortColumn;
    if FSortAscending then
      ResultsTree.Header.SortDirection := sdAscending
    else
      ResultsTree.Header.SortDirection := sdDescending;
    if FSortColumn = 0 then
      SortGroupsBySize(FSortAscending)
    else
      SortMembers(FSortColumn, FSortAscending);
    BuildTree(False, FocusFile);
  finally
    EndLongOperation;
  end;
end;

function TFormSession.ResolveSelectionContext(out GroupIndex, MemberIndex: Integer): Boolean;
var
  G, M: Integer;
begin
  GroupIndex := -1;
  MemberIndex := -1;
  Result := Assigned(FGroups) and (FSelectionContextFileName <> '');
  if not Result then
    Exit;
  for G := 0 to FGroups.Count - 1 do
    for M := 0 to High(FGroups[G].Members) do
      if SameText(FGroups[G].Members[M].Info.FileName, FSelectionContextFileName) then
      begin
        GroupIndex := G;
        MemberIndex := M;
        Exit(True);
      end;
  Result := False;
end;

function TFormSession.SelectionContextValid: Boolean;
var
  GroupIndex, MemberIndex: Integer;
begin
  Result := ResolveSelectionContext(GroupIndex, MemberIndex);
end;

procedure TFormSession.SelectionMenuPopup(Sender: TObject);
begin
  // A toolbar dropdown has no current file. Context popups set the flag
  // before opening the same menu and keep the selected file available.
  if not FSelectionMenuHasFileContext then
    FSelectionContextFileName := '';
  RefreshActionStates;
end;

procedure TFormSession.ShowSelectionMenuAt(const ScreenPoint: TPoint; ContextGroup, ContextMember: Integer);
begin
  FSelectionContextFileName := '';
  if Assigned(FGroups) and (ContextGroup >= 0) and (ContextGroup < FGroups.Count) and (ContextMember >= 0) and (ContextMember < Length(FGroups[ContextGroup].Members))
    then
    FSelectionContextFileName := FGroups[ContextGroup].Members[ContextMember].Info.FileName;
  RefreshActionStates;
  FSelectionMenuHasFileContext := True;
  try
    SelectionMenu.Popup(ScreenPoint.X, ScreenPoint.Y);
  finally
    // The selected command can be dispatched after Popup returns, so its
    // action is responsible for clearing FSelectionContextFileName.
    FSelectionMenuHasFileContext := False;
  end;
end;

procedure TFormSession.ResultsTreeMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
begin
  Handled := False;
  if not (ssShift in Shift) or (WheelDelta = 0) then
    Exit;

  if WheelDelta < 0 then
    Handled := NavigateToAdjacentGroup(1)
  else
    Handled := NavigateToAdjacentGroup(-1);
end;

procedure TFormSession.ResultsTreeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if not (ssShift in Shift) then
    Exit;

  case Key of
    VK_UP:
      if NavigateToAdjacentGroup(-1) then
        Key := 0;
    VK_DOWN:
      if NavigateToAdjacentGroup(1) then
        Key := 0;
  end;
end;

function TFormSession.NavigateToAdjacentGroup(Direction: Integer): Boolean;
var
  CurrentNode, GroupNode, TargetNode: PVirtualNode;
  Data: PNodeData;
begin
  Result := False;
  if (Direction = 0) or FUpdatingTree then
    Exit;

  CurrentNode := ResultsTree.FocusedNode;
  if not Assigned(CurrentNode) then
    Exit;
  Data := ResultsTree.GetNodeData(CurrentNode);
  if not Assigned(Data) then
    Exit;
  if Data.Kind = nkFile then
    GroupNode := CurrentNode.Parent
  else
    GroupNode := CurrentNode;
  if not Assigned(GroupNode) or (GroupNode = ResultsTree.RootNode) then
    Exit;

  Result := True;
  if Direction > 0 then
    TargetNode := ResultsTree.GetNextSibling(GroupNode)
  else
    TargetNode := ResultsTree.GetPreviousSibling(GroupNode);
  if not Assigned(TargetNode) then
    Exit;

  ResultsTree.FocusedNode := TargetNode;
  ResultsTree.Selected[TargetNode] := True;
  ResultsTree.ScrollIntoView(TargetNode, False);
end;

procedure TFormSession.ResultsTreeMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Node: PVirtualNode;
  Data: PNodeData;
  P: TPoint;
begin
  if (Button <> mbRight) or Assigned(FWorker) or FDeleting then
    Exit;
  Node := ResultsTree.GetNodeAt(X, Y);
  if not Assigned(Node) then
    Exit;
  Data := ResultsTree.GetNodeData(Node);
  if not Assigned(Data) or (Data.Kind <> nkFile) then
    Exit;
  ResultsTree.ClearSelection;
  ResultsTree.FocusedNode := Node;
  ResultsTree.Selected[Node] := True;
  P := ResultsTree.ClientToScreen(Point(X, Y));
  ShowSelectionMenuAt(P, Data.GroupIndex, Data.MemberIndex);
end;

procedure TFormSession.RemoveFilesFromSession(const FileNames: TArray<string>);
var
  Removed: TDictionary<string, Boolean>;
  ClassCounts: TDictionary<Integer, Integer>;
  Members: TList<TGroupMember>;
  Group: TImageGroup;
  Member: TGroupMember;
  G, I, Count: Integer;
  FileName, FocusFile: string;
  Changed, ReferenceRemoved: Boolean;
begin
  if Length(FileNames) = 0 then
    Exit;
  FocusFile := FocusedFileName;
  Removed := TDictionary<string, Boolean>.Create;
  ClassCounts := TDictionary<Integer, Integer>.Create;
  Members := TList<TGroupMember>.Create;
  try
    for FileName in FileNames do
    begin
      Removed.AddOrSetValue(FileName, True);
      FChecked.Remove(FileName);
    end;
    for G := FGroups.Count - 1 downto 0 do
    begin
      Group := FGroups[G];
      Members.Clear;
      Changed := False;
      ReferenceRemoved := False;
      for Member in Group.Members do
        if Removed.ContainsKey(Member.Info.FileName) then
        begin
          Changed := True;
          ReferenceRemoved := ReferenceRemoved or Member.IsReference;
        end
        else
          Members.Add(Member);
      if not Changed then
        Continue;
      if Members.Count = 0 then
      begin
        FMetricReferences.Remove(Group.Id);
        FGroups.Delete(G);
        Continue;
      end;
      Group.Members := Members.ToArray;
      CalculateGroupQuality(Group);

      // ExactClass was established during the scan. Removing members cannot
      // change the equivalence of the remaining files, so no image decoding
      // or pairwise comparison is needed here.
      ClassCounts.Clear;
      for Member in Group.Members do
      begin
        Count := 0;
        ClassCounts.TryGetValue(Member.ExactClass, Count);
        ClassCounts.AddOrSetValue(Member.ExactClass, Count + 1);
      end;
      for I := 0 to High(Group.Members) do
      begin
        Count := 0;
        ClassCounts.TryGetValue(Group.Members[I].ExactClass, Count);
        Group.Members[I].HasIdenticalPeer := Count > 1;
        if ReferenceRemoved then
          Group.Members[I].Metrics := Default(TComparison);
      end;
      if ReferenceRemoved then
        FMetricReferences.Remove(Group.Id);
      FGroups[G] := Group;
    end;
    if FSortColumn = 0 then
      SortGroupsBySize(FSortAscending)
    else if FSortColumn > 0 then
      SortMembers(FSortColumn, FSortAscending);
    ClearPreviews;
    BuildTree(False, FocusFile);
    SetModified(True);
  finally
    Members.Free;
    ClassCounts.Free;
    Removed.Free;
  end;
end;

function TFormSession.SelectedFiles: TArray<string>;
var
  Selected: TList<string>;
  Group: TImageGroup;
  Member: TGroupMember;
  IsChecked: Boolean;
begin
  CaptureChecks;
  Selected := TList<string>.Create;
  try
    for Group in FGroups do
      for Member in Group.Members do
        if FChecked.TryGetValue(Member.Info.FileName, IsChecked) and IsChecked and (Selected.IndexOf(Member.Info.FileName) < 0) then
          Selected.Add(Member.Info.FileName);
    Result := Selected.ToArray;
  finally
    Selected.Free;
  end;
end;

procedure TFormSession.UpdateMovedFiles(const MovedFiles: TDictionary<string, string>);
var
  Group: TImageGroup;
  G, M: Integer;
  OldName, NewName, FocusFile: string;
begin
  FocusFile := FocusedFileName;
  for G := 0 to FGroups.Count - 1 do
  begin
    Group := FGroups[G];
    for M := 0 to High(Group.Members) do
    begin
      OldName := Group.Members[M].Info.FileName;
      if MovedFiles.TryGetValue(OldName, NewName) then
      begin
        Group.Members[M].Info.FileName := NewName;
        FChecked.Remove(OldName);
        if SameText(FocusFile, OldName) then
          FocusFile := NewName;
      end;
    end;
    FGroups[G] := Group;
  end;
  ClearPreviews;
  BuildTree(False, FocusFile);
  if MovedFiles.Count > 0 then
    SetModified(True);
end;

procedure TFormSession.ActionDeleteSelectedExecute(Sender: TObject);
var
  Selected, Recycled: TList<string>;
  FileName, ErrorText: string;
  Failures: Integer;
begin
  if Assigned(FWorker) or FDeleting then
    Exit;
  Selected := TList<string>.Create;
  Recycled := TList<string>.Create;
  try
    Selected.AddRange(SelectedFiles);
    if Selected.Count = 0 then
      Exit;
    if MessageDlg(Format(rsRecycleConfirmFmt, [Selected.Count]), mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
      Exit;
    BeginLongOperation;
    try
      FDeleting := True;
      RefreshActionStates;
      ResultsTree.Enabled := False;
      CloseFullSize(False);
      Failures := 0;
      try
        for FileName in Selected do
        begin
          SetStatusMessage(Format(rsMovingToRecycleBinFmt, [FileName]));
          if RecycleFile(Handle, FileName, ErrorText) then
            Recycled.Add(FileName)
          else
          begin
            Inc(Failures);
            FErrors.Add(FileName + ': ' + ErrorText);
          end;
        end;
        RemoveFilesFromSession(Recycled.ToArray);
        UpdateResultsCaption;
        SetStatusMessage(Format(rsRecycleSummaryFmt, [Recycled.Count, Failures]));
        if Failures > 0 then
          MessageDlg(Format(rsRecycleFailuresFmt, [Failures, sLineBreak]), mtWarning, [mbOK], 0);
      finally
        FDeleting := False;
        ResultsTree.Enabled := True;
        RefreshActionStates;
      end;
    finally
      EndLongOperation;
    end;
  finally
    Recycled.Free;
    Selected.Free;
  end;
end;

procedure TFormSession.ActionMoveSelectedExecute(Sender: TObject);
var
  Selected: TArray<string>;
  MovedFiles: TDictionary<string, string>;
  SourceFile, DestinationFile, ErrorText, DestinationRoot, SearchRoot: string;
  Failures: Integer;
begin
  if Assigned(FWorker) or FDeleting then
    Exit;
  Selected := SelectedFiles;
  if Length(Selected) = 0 then
    Exit;
  MoveFolderDialog.Title := rsMoveFolderDialogTitle;
  if not MoveFolderDialog.Execute(Handle) then
    Exit;
  DestinationRoot := MoveFolderDialog.FileName;
  if MessageDlg(Format(rsMoveConfirmFmt, [Length(Selected), DestinationRoot]), mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  BeginLongOperation;
  try
    SearchRoot := CommonSearchRoot(PathsMemo.Lines);
    MovedFiles := TDictionary<string, string>.Create;
    FDeleting := True;
    RefreshActionStates;
    ResultsTree.Enabled := False;
    CloseFullSize(False);
    Failures := 0;
    try
      for SourceFile in Selected do
      begin
        SetStatusMessage(Format(rsMovingToFolderFmt, [SourceFile]));
        if MoveFilePreservingStructure(SourceFile, SearchRoot, DestinationRoot, DestinationFile, ErrorText) then
          MovedFiles.Add(SourceFile, DestinationFile)
        else
        begin
          Inc(Failures);
          FErrors.Add(SourceFile + ': ' + ErrorText);
        end;
      end;
      UpdateMovedFiles(MovedFiles);
      UpdateResultsCaption;
      SetStatusMessage(Format(rsMoveSummaryFmt, [MovedFiles.Count, Failures]));
      if Failures > 0 then
        MessageDlg(Format(rsMoveFailuresFmt, [Failures, sLineBreak]), mtWarning, [mbOK], 0);
    finally
      FDeleting := False;
      ResultsTree.Enabled := True;
      MovedFiles.Free;
      RefreshActionStates;
    end;
  finally
    EndLongOperation;
  end;
end;

procedure TFormSession.ActionLoadSessionExecute(Sender: TObject);
begin
  if not OpenSessionDialog.Execute(Handle) then
    Exit;
  try
    LoadDocument(OpenSessionDialog.FileName);
  except
    on E: Exception do
      MessageDlg(Format(rsSessionLoadErrorFmt, [sLineBreak, E.Message]), mtError, [mbOK], 0);
  end;
end;

procedure TFormSession.ActionNewSessionExecute(Sender: TObject);
begin
  if Assigned(FWorker) then
    Exit;
  CloseFullSize(False);
  PathsMemo.Clear;
  SetSearchOptions(8, True);
  SetShowSingletonGroups(False);
  FGroups.Clear;
  FMetricReferences.Clear;
  FScannedFileCount := 0;
  FChecked.Clear;
  FErrors.Clear;
  ResultsTree.Clear;
  ClearPreviews;
  ResultsLabel.Caption := rsInitialResultsCaption;
  SetModified(True);
  SetStatusMessage(rsSessionCleared);
  StatusProgress.Style := pbstNormal;
  StatusProgress.Max := 100;
  StatusProgress.Position := 0;
  SetProgressVisible(False);
  RefreshActionStates;
end;

procedure TFormSession.RecalculateReferenceMetrics(var Group: TImageGroup);
var
  ReferenceSignature, MemberSignature: TImageSignature;
  ReferenceIndex, M: Integer;
begin
  ReferenceIndex := ReferenceMemberIndex(Group);
  if ReferenceIndex < 0 then
    Exit;
  for M := 0 to High(Group.Members) do
    Group.Members[M].Metrics := Default(TComparison);
  try
    ReferenceSignature := LoadSignature(Group.Members[ReferenceIndex].Info.FileName);
  except
    on E: Exception do
    begin
      FErrors.Add(Group.Members[ReferenceIndex].Info.FileName + ': ' + E.Message);
      Exit;
    end;
  end;
  for M := 0 to High(Group.Members) do
  begin
    if M = ReferenceIndex then
    begin
      Group.Members[M].Metrics.Structural := 1;
      Group.Members[M].Metrics.WorstStructural := 1;
      Continue;
    end;
    try
      MemberSignature := LoadSignature(Group.Members[M].Info.FileName);
      StructuralMetrics(ReferenceSignature, MemberSignature, Group.Members[M].Metrics);
    except
      on E: Exception do
        FErrors.Add(Group.Members[M].Info.FileName + ': ' + E.Message);
    end;
  end;
end;

procedure TFormSession.SetReferenceFile(const FileName: string);
var
  G, M, TargetMember: Integer;
  Group: TImageGroup;
  FocusFile: string;
begin
  if Assigned(FWorker) or FDeleting or (FileName = '') then
    Exit;
  BeginLongOperation;
  try
    CaptureChecks;
    FocusFile := FileName;
    for G := 0 to FGroups.Count - 1 do
    begin
      Group := FGroups[G];
      TargetMember := -1;
      for M := 0 to High(Group.Members) do
        if SameText(Group.Members[M].Info.FileName, FileName) then
        begin
          TargetMember := M;
          Break;
        end;
      if TargetMember < 0 then
        Continue;
      for M := 0 to High(Group.Members) do
        Group.Members[M].IsReference := M = TargetMember;
      FGroups[G] := Group;
      FMetricReferences.Remove(Group.Id);
      ClearPreviews;
      BuildTree(False, FocusFile);
      if Assigned(ResultsTree.FocusedNode) then
        ShowNode(ResultsTree.FocusedNode);
      SetModified(True);
      SetStatusMessage(Format(rsReferenceFileUpdatedFmt, [FileName]));
      Exit;
    end;
  finally
    EndLongOperation;
  end;
end;

procedure TFormSession.ActionSetCurrentAsReferenceExecute(Sender: TObject);
var
  GroupIndex, MemberIndex: Integer;
  FileName: string;
begin
  try
    if not ResolveSelectionContext(GroupIndex, MemberIndex) then
      Exit;
    FileName := FGroups[GroupIndex].Members[MemberIndex].Info.FileName;
    SetReferenceFile(FileName);
  finally
    FSelectionContextFileName := '';
    RefreshActionStates;
  end;
end;

function NativeSHOpenFolderAndSelectItems(pidlFolder: PItemIDList; cidl: UINT; apidl: Pointer; dwFlags: DWORD): HRESULT; stdcall; external 'shell32.dll' name
  'SHOpenFolderAndSelectItems';

function OpenFolderAndSelectFile(const FileName: string): HRESULT;
var
  FullPidl, FolderPidl, ChildPidl: PItemIDList;
  ChildPidls: array[0..0] of PItemIDList;
  InitResult: HRESULT;
  UninitializeCOM: Boolean;
begin
  InitResult := CoInitializeEx(nil, COINIT_APARTMENTTHREADED);
  UninitializeCOM := Succeeded(InitResult);
  if Failed(InitResult) and (InitResult <> RPC_E_CHANGED_MODE) then
    Exit(InitResult);
  FullPidl := nil;
  FolderPidl := nil;
  ChildPidl := nil;
  try
    FullPidl := ILCreateFromPath(PChar(FileName));
    if not Assigned(FullPidl) then
      Exit(E_FAIL);
    FolderPidl := ILClone(FullPidl);
    ChildPidl := ILClone(ILFindLastID(FullPidl));
    if not Assigned(FolderPidl) or not Assigned(ChildPidl) then
      Exit(E_OUTOFMEMORY);
    if not ILRemoveLastID(FolderPidl) then
      Exit(E_FAIL);
    ChildPidls[0] := ChildPidl;
    Result := NativeSHOpenFolderAndSelectItems(FolderPidl, Length(ChildPidls), @ChildPidls[0], 0);
  finally
    if Assigned(ChildPidl) then
      ILFree(ChildPidl);
    if Assigned(FolderPidl) then
      ILFree(FolderPidl);
    if Assigned(FullPidl) then
      ILFree(FullPidl);
    if UninitializeCOM then
      CoUninitialize;
  end;
end;

procedure TFormSession.ActionNewSessionFromFolderExecute(Sender: TObject);
var
  GroupIndex, MemberIndex: Integer;
  Folder: string;
begin
  try
    if FDeleting or not ResolveSelectionContext(GroupIndex, MemberIndex) then
      Exit;
    Folder := ExtractFilePath(ExpandFileName(FGroups[GroupIndex].Members[MemberIndex].Info.FileName));
    if not DirectoryExists(Folder) then
    begin
      MessageDlg(Format(rsFolderNotFoundFmt, [Folder]), mtError, [mbOK], 0);
      Exit;
    end;
    if not (Application.MainForm is TFormMain) then
      Exit;
    TFormMain(Application.MainForm).NewSession(Folder);
  finally
    FSelectionContextFileName := '';
    RefreshActionStates;
  end;
end;

procedure TFormSession.PreviewContextPopup(Sender: TObject; MousePos: TPoint; var Handled: Boolean);
var
  Card: TPreviewCard;
  ScreenPoint: TPoint;
begin
  Handled := True;
  if FullSizeVisible then
  begin
    CloseFullSize(True);
    Exit;
  end;
  for Card in FPreviewCards do
    if (Sender = Card.Image) or (Sender = Card.IdentityIcon) or
      (Sender = Card.Caption) or (Sender = Card.Panel) then
    begin
      if (MousePos.X = -1) and (MousePos.Y = -1) then
        ScreenPoint := Card.Image.ClientToScreen(Point(0, 0))
      else
        ScreenPoint := TControl(Sender).ClientToScreen(MousePos);
      ShowSelectionMenuAt(ScreenPoint, FSelectedGroup, Card.MemberIndex);
      Exit;
    end;
end;

procedure TFormSession.ActionOpenInExplorerExecute(Sender: TObject);
var
  GroupIndex, MemberIndex: Integer;
  FileName: string;
  OpenResult: HRESULT;
begin
  try
    if not ResolveSelectionContext(GroupIndex, MemberIndex) then
      Exit;
    FileName := FGroups[GroupIndex].Members[MemberIndex].Info.FileName;
    if not FileExists(FileName) then
    begin
      MessageDlg(rsFileUnavailable, mtError, [mbOK], 0);
      Exit;
    end;
    OpenResult := OpenFolderAndSelectFile(FileName);
    if Failed(OpenResult) then
      MessageDlg(Format(rsExplorerOpenFailedFmt, [Cardinal(OpenResult)]), mtError, [mbOK], 0);
  finally
    FSelectionContextFileName := '';
    RefreshActionStates;
  end;
end;

procedure TFormSession.ApplyReferenceCriterion(Criterion: TReferenceCriterion);
var
  G, M, Best: Integer;
  Group: TImageGroup;
  FocusFile: string;

  function IsBetter(const Candidate, Current: TGroupMember): Boolean;
  var
    CandidatePixels, CurrentPixels: Int64;
  begin
    CandidatePixels := Int64(Candidate.Info.Width) * Candidate.Info.Height;
    CurrentPixels := Int64(Current.Info.Width) * Current.Info.Height;
    case Criterion of
      rcHighestQuality:
        Result := Candidate.QualityScore > Current.QualityScore;
      rcHighestResolution:
        Result := CandidatePixels > CurrentPixels;
      rcLargestFile:
        Result := Candidate.Info.Bytes > Current.Info.Bytes;
      rcNewest:
        Result := Candidate.Info.Modified > Current.Info.Modified;
      rcLowestQuality:
        Result := Candidate.QualityScore < Current.QualityScore;
      rcLowestResolution:
        Result := CandidatePixels < CurrentPixels;
      rcSmallestFile:
        Result := Candidate.Info.Bytes < Current.Info.Bytes;
      rcOldest:
        Result := Candidate.Info.Modified < Current.Info.Modified;
    else
      Result := False;
    end;
  end;

begin
  BeginLongOperation;
  try
    CaptureChecks;
    FocusFile := FocusedFileName;
    for G := 0 to FGroups.Count - 1 do
    begin
      Group := FGroups[G];
      if Length(Group.Members) = 0 then
        Continue;
      Best := 0;
      for M := 1 to High(Group.Members) do
        if IsBetter(Group.Members[M], Group.Members[Best]) then
          Best := M;
      for M := 0 to High(Group.Members) do
        Group.Members[M].IsReference := M = Best;
      // Recomputing every image in every group here made this action
      // proportional to the entire library and blocked the UI. Metrics
      // are refreshed once, on demand, when a group is previewed.
      FGroups[G] := Group;
    end;
    ClearPreviews;
    BuildTree(False, FocusFile);
    if Assigned(ResultsTree.FocusedNode) then
      ShowNode(ResultsTree.FocusedNode);
    SetModified(True);
    SetStatusMessage(rsReferencesUpdated);
  finally
    EndLongOperation;
  end;
end;

procedure TFormSession.ApplyGroupSelection(Criterion: TGroupSelectionCriterion);
var
  G, M, ReferenceIndex, ReferenceClass: Integer;
  SelectMember: Boolean;
  FocusFile: string;
begin
  BeginLongOperation;
  try
    CaptureChecks;
    FocusFile := FocusedFileName;
    FChecked.Clear;
    for G := 0 to FGroups.Count - 1 do
    begin
      ReferenceIndex := ReferenceMemberIndex(FGroups[G]);
      if ReferenceIndex < 0 then
        Continue;
      ReferenceClass := FGroups[G].Members[ReferenceIndex].ExactClass;
      for M := 0 to High(FGroups[G].Members) do
      begin
        SelectMember := False;
        case Criterion of
          gscAllExceptReference:
            SelectMember := M <> ReferenceIndex;
          gscIdenticalToReference:
            SelectMember := (M <> ReferenceIndex) and (FGroups[G].Members[M].ExactClass = ReferenceClass);
          gscDifferentFromReference:
            SelectMember := (M <> ReferenceIndex) and (FGroups[G].Members[M].ExactClass <> ReferenceClass);
        end;
        if SelectMember then
          FChecked.AddOrSetValue(FGroups[G].Members[M].Info.FileName, True);
      end;
    end;
    BuildTree(False, FocusFile);
    SetModified(True);
    SetStatusMessage(rsAutoSelectionApplied);
  finally
    EndLongOperation;
  end;
end;

procedure TFormSession.ApplyFolderSelection(SameFolder: Boolean);
var
  G, M, ContextGroup: Integer;
  ContextFolder, CandidateFolder, FocusFile: string;
begin
  if not ResolveSelectionContext(ContextGroup, M) then
    Exit;
  BeginLongOperation;
  try
    ContextFolder := ExcludeTrailingPathDelimiter(ExpandFileName(ExtractFilePath(FGroups[ContextGroup].Members[M].Info.FileName)));
    FocusFile := FocusedFileName;
    CaptureChecks;
    FChecked.Clear;
    for G := 0 to FGroups.Count - 1 do
    begin
      if (G = ContextGroup) or not GroupIsVisible(FGroups[G]) then
        Continue;
      for M := 0 to High(FGroups[G].Members) do
      begin
        CandidateFolder := ExcludeTrailingPathDelimiter(ExpandFileName(ExtractFilePath(FGroups[G].Members[M].Info.FileName)));
        if SameText(CandidateFolder, ContextFolder) = SameFolder then
          FChecked.AddOrSetValue(FGroups[G].Members[M].Info.FileName, True);
      end;
    end;
    BuildTree(False, FocusFile);
    SetModified(True);
    SetStatusMessage(rsFolderSelectionApplied);
  finally
    EndLongOperation;
  end;
end;

procedure TFormSession.ActionReferenceHighestQualityExecute(Sender: TObject);
begin
  ApplyReferenceCriterion(rcHighestQuality);
end;

procedure TFormSession.ActionReferenceHighestResolutionExecute(Sender: TObject);
begin
  ApplyReferenceCriterion(rcHighestResolution);
end;

procedure TFormSession.ActionReferenceLargestFileExecute(Sender: TObject);
begin
  ApplyReferenceCriterion(rcLargestFile);
end;

procedure TFormSession.ActionReferenceNewestExecute(Sender: TObject);
begin
  ApplyReferenceCriterion(rcNewest);
end;

procedure TFormSession.ActionReferenceLowestQualityExecute(Sender: TObject);
begin
  ApplyReferenceCriterion(rcLowestQuality);
end;

procedure TFormSession.ActionReferenceLowestResolutionExecute(Sender: TObject);
begin
  ApplyReferenceCriterion(rcLowestResolution);
end;

procedure TFormSession.ActionReferenceSmallestFileExecute(Sender: TObject);
begin
  ApplyReferenceCriterion(rcSmallestFile);
end;

procedure TFormSession.ActionReferenceOldestExecute(Sender: TObject);
begin
  ApplyReferenceCriterion(rcOldest);
end;

procedure TFormSession.ActionSelectAllExceptReferenceExecute(Sender: TObject);
begin
  ApplyGroupSelection(gscAllExceptReference);
end;

procedure TFormSession.ActionSelectIdenticalToReferenceExecute(Sender: TObject);
begin
  ApplyGroupSelection(gscIdenticalToReference);
end;

procedure TFormSession.ActionSelectDifferentFromReferenceExecute(Sender: TObject);
begin
  ApplyGroupSelection(gscDifferentFromReference);
end;

procedure TFormSession.ActionSelectOtherGroupsSameFolderExecute(Sender: TObject);
begin
  try
    ApplyFolderSelection(True);
  finally
    FSelectionContextFileName := '';
  end;
end;

procedure TFormSession.ActionSelectOtherGroupsDifferentFolderExecute(Sender: TObject);
begin
  try
    ApplyFolderSelection(False);
  finally
    FSelectionContextFileName := '';
  end;
end;

procedure TFormSession.ActionEnsureUnselectedExecute(Sender: TObject);
var
  G, M: Integer;
  AllSelected, IsSelected: Boolean;
begin
  BeginLongOperation;
  try
    CaptureChecks;
    for G := 0 to FGroups.Count - 1 do
    begin
      AllSelected := Length(FGroups[G].Members) > 0;
      for M := 0 to High(FGroups[G].Members) do
      begin
        IsSelected := False;
        FChecked.TryGetValue(FGroups[G].Members[M].Info.FileName, IsSelected);
        if not IsSelected then
        begin
          AllSelected := False;
          Break
        end;
      end;
      if AllSelected then
      begin
        for M := 0 to High(FGroups[G].Members) do
          if FGroups[G].Members[M].IsReference then
          begin
            FChecked.AddOrSetValue(FGroups[G].Members[M].Info.FileName, False);
            Break;
          end;
      end;
    end;
    BuildTree(False);
    SetModified(True);
    SetStatusMessage(rsGroupKeepsUnselectedFile);
  finally
    EndLongOperation;
  end;
end;

procedure TFormSession.ActionClearSelectionsExecute(Sender: TObject);
begin
  BeginLongOperation;
  try
    FChecked.Clear;
    BuildTree(False);
    SetModified(True);
    SetStatusMessage(rsAllSelectionsCleared);
  finally
    EndLongOperation;
  end;
end;

procedure TFormSession.ResultsTreeChange(Sender: TBaseVirtualTree; Node: PVirtualNode);
begin
  if not FUpdatingTree then
    ShowNode(Node);
end;

procedure TFormSession.ResultsTreeChecked(Sender: TBaseVirtualTree; Node: PVirtualNode);
var
  Data: PNodeData;
  FileName: string;
  WasChecked, IsChecked: Boolean;
begin
  if FUpdatingTree or not Assigned(Node) then
    Exit;
  Data := Sender.GetNodeData(Node);
  if Assigned(Data) and (Data.Kind = nkFile) and (Data.GroupIndex < FGroups.Count) and (Data.MemberIndex < Length(FGroups[Data.GroupIndex].Members)) then
  begin
    FileName := FGroups[Data.GroupIndex].Members[Data.MemberIndex].Info.FileName;
    WasChecked := False;
    FChecked.TryGetValue(FileName, WasChecked);
    IsChecked := Sender.CheckState[Node] = csCheckedNormal;
    FChecked.AddOrSetValue(FileName, IsChecked);
    if WasChecked <> IsChecked then
      SetModified(True);
  end;
  RefreshActionStates;
  UpdateCheckedSizeStatus;
end;

procedure TFormSession.ResultsTreeNodeDblClick(Sender: TBaseVirtualTree; const HitInfo: THitInfo);
var
  Data: PNodeData;
begin
  if not Assigned(HitInfo.HitNode) then
    Exit;
  Data := ResultsTree.GetNodeData(HitInfo.HitNode);
  if not Assigned(Data) or (Data.Kind <> nkFile) or (Data.GroupIndex < 0) or (Data.GroupIndex >= FGroups.Count) or (Data.MemberIndex < 0) or (Data.MemberIndex
    >= Length(FGroups[Data.GroupIndex].Members)) then
    Exit;
  ShowNode(HitInfo.HitNode);
  if (Data.MemberIndex < FPreviewCards.Count) then
    PreviewImageClick(FPreviewCards[Data.MemberIndex].Image);
end;

procedure TFormSession.ShowNode(Node: PVirtualNode);
var
  Data: PNodeData;
  GroupIndex, MemberIndex: Integer;
  G: TImageGroup;
begin
  if not Assigned(Node) then
    Exit;
  Data := ResultsTree.GetNodeData(Node);
  if not Assigned(Data) then
    Exit;
  GroupIndex := Data.GroupIndex;
  if (GroupIndex < 0) or (GroupIndex >= FGroups.Count) then
    Exit;
  G := FGroups[GroupIndex];
  if Length(G.Members) < 1 then
    Exit;
  BeginLongOperation;
  try
    if Data.Kind = nkGroup then
      MemberIndex := 0
    else
      MemberIndex := Data.MemberIndex;
    if (FSelectedGroup <> GroupIndex) or (FPreviewMemberCount <> Length(G.Members)) then
    begin
      FSelectedGroup := GroupIndex;
      BuildPreviews(GroupIndex)
    end
    else if (MemberIndex >= 0) and (MemberIndex < FPreviewCards.Count) then
      LoadPreview(FPreviewCards[MemberIndex], G.Members[MemberIndex]);
    FSelectedGroup := GroupIndex;
    FSelectedMember := MemberIndex;
    UpdatePreviewSelection;
  finally
    EndLongOperation;
  end;
end;

procedure TFormSession.ClearPreviews;
begin
  FPreviewCards.Clear;
  FSelectedGroup := -1;
  FSelectedMember := -1;
  FPreviewMemberCount := 0;
end;

procedure TFormSession.BuildPreviews(GroupIndex: Integer);
var
  I, ReferenceIndex: Integer;
  Card: TPreviewCard;
  Group: TImageGroup;
  ReferenceFile, CachedReference: string;
begin
  FPreviewCards.Clear;
  if (GroupIndex < 0) or (GroupIndex >= FGroups.Count) then
    Exit;
  Group := FGroups[GroupIndex];
  ReferenceIndex := ReferenceMemberIndex(Group);
  if ReferenceIndex >= 0 then
  begin
    ReferenceFile := Group.Members[ReferenceIndex].Info.FileName;
    if (not FMetricReferences.TryGetValue(Group.Id, CachedReference)) or (not SameText(CachedReference, ReferenceFile)) then
    begin
      RecalculateReferenceMetrics(Group);
      FGroups[GroupIndex] := Group;
      FMetricReferences.AddOrSetValue(Group.Id, ReferenceFile);
    end;
  end;
  for I := 0 to High(Group.Members) do
  begin
    Card := TPreviewCard.Create(Self, PreviewScroll);
    Card.MemberIndex := I;
    Card.Image.Cursor := crHandPoint;
    Card.Image.OnClick := PreviewImageClick;
    Card.Image.OnContextPopup := PreviewContextPopup;
    Card.IdentityIcon.Cursor := crHandPoint;
    Card.IdentityIcon.OnClick := PreviewImageClick;
    Card.IdentityIcon.OnContextPopup := PreviewContextPopup;
    Card.Caption.OnContextPopup := PreviewContextPopup;
    Card.Panel.OnContextPopup := PreviewContextPopup;
    FPreviewCards.Add(Card);
    LoadPreview(Card, Group.Members[I]);
  end;
  FPreviewMemberCount := FPreviewCards.Count;
  LayoutPreviews;
end;

procedure TFormSession.PreviewImageClick(Sender: TObject);
var
  I: Integer;
  Card: TPreviewCard;
  Bounds: TRect;
begin
  if Assigned(FFullSizeForm) then
  begin
    CloseFullSize(True);
    Exit;
  end;
  Card := nil;
  for I := 0 to FPreviewCards.Count - 1 do
    if (FPreviewCards[I].Image = Sender) or
      (FPreviewCards[I].IdentityIcon = Sender) then
    begin
      Card := FPreviewCards[I];
      Break;
    end;
  if not Assigned(Card) or (Card.Image.Picture.Graphic = nil) then
    Exit;

  FFullSizeForm := TForm.CreateNew(Self);
  FFullSizeForm.BorderStyle := bsNone;
  FFullSizeForm.Caption := Card.Caption.Hint;
  FFullSizeForm.Color := clBlack;
  FFullSizeForm.FormStyle := fsStayOnTop;
  FFullSizeForm.KeyPreview := True;
  FFullSizeForm.Scaled := False;
  FFullSizeForm.OnDeactivate := FullSizeFormDeactivate;
  FFullSizeForm.OnDestroy := FullSizeFormDestroy;
  FFullSizeForm.OnKeyDown := FullSizeKeyDown;
  FFullSizeForm.OnMouseMove := FullSizeImageMouseMove;
  FFullSizeForm.OnMouseUp := FullSizeImageMouseUp;
  FFullSizeForm.OnMouseWheel := FullSizeMouseWheel;
  FFullSizeForm.Position := poDesigned;

  FFullSizeView := TFullSizeView.Create(FFullSizeForm);
  FFullSizeView.Parent := FFullSizeForm;
  FFullSizeView.Align := alClient;
  FFullSizeView.OnMouseDown := FullSizeImageMouseDown;
  FFullSizeView.OnMouseMove := FullSizeImageMouseMove;
  FFullSizeView.OnMouseUp := FullSizeImageMouseUp;
  FFullSizeView.OnMouseWheel := FullSizeMouseWheel;

  Bounds := Monitor.BoundsRect;
  FFullSizeForm.SetBounds(Bounds.Left, Bounds.Top, Bounds.Width, Bounds.Height);
  if not DisplayFullSizeMember(I, False) then
  begin
    CloseFullSize(False);
    Exit;
  end;
  FFullSizeForm.Show;
  FFullSizeForm.BringToFront;
  FFullSizeForm.SetFocus;
end;

procedure TFormSession.CloseFullSize(Deferred: Boolean);
var
  Form: TForm;
begin
  Form := FFullSizeForm;
  if not Assigned(Form) or FFullSizeClosing then
    Exit;
  FFullSizeMemberIndex := -1;
  FPanning := False;
  ReleaseCapture;
  Form.Hide;
  if Deferred then
  begin
    FFullSizeClosing := True;
    Form.Release;
  end
  else
  begin
    FFullSizeForm := nil;
    FFullSizeView := nil;
    Form.Free;
  end;
end;

function TFormSession.MemberRelationship(GroupIndex,
  MemberIndex: Integer): TImageRelationship;
var
  Group: TImageGroup;
  ReferenceIndex: Integer;
begin
  Result := irSimilar;
  if (GroupIndex < 0) or (GroupIndex >= FGroups.Count) then
    Exit;
  Group := FGroups[GroupIndex];
  if (MemberIndex < 0) or (MemberIndex >= Length(Group.Members)) then
    Exit;
  if Group.Members[MemberIndex].IsReference then
    Exit(irReference);
  ReferenceIndex := ReferenceMemberIndex(Group);
  if (ReferenceIndex >= 0) and
    (Group.Members[MemberIndex].ExactClass =
      Group.Members[ReferenceIndex].ExactClass) then
    Result := irIdentical;
end;

function TFormSession.MemberClassificationText(GroupIndex,
  MemberIndex: Integer): string;
begin
  case MemberRelationship(GroupIndex, MemberIndex) of
    irReference:
      Result := rsFullSizeReference;
    irIdentical:
      Result := rsFullSizeIdentical;
  else
    Result := rsFullSizeSimilar;
  end;
end;

function TFormSession.MemberIdentityImageName(GroupIndex,
  MemberIndex: Integer): string;
begin
  case MemberRelationship(GroupIndex, MemberIndex) of
    irReference:
      Result := 'file-reference';
    irIdentical:
      Result := 'file-identical';
  else
    Result := 'file-different';
  end;
end;

procedure TFormSession.UpdatePreviewIdentityIcon(Card: TPreviewCard;
  GroupIndex, MemberIndex: Integer);
var
  ImageIndex: Integer;
begin
  Card.IdentityIcon.Visible := False;
  Card.IdentityIcon.Images := nil;
  Card.IdentityIcon.ImageIndex := -1;
  if not Assigned(ResultsTree.Images) then
    Exit;
  ImageIndex := ResultsTree.Images.GetIndexByName(
    MemberIdentityImageName(GroupIndex, MemberIndex));
  if ImageIndex < 0 then
    Exit;

  Card.IdentityIcon.Images := ResultsTree.Images;
  Card.IdentityIcon.ImageIndex := ImageIndex;
  Card.IdentityIcon.SetBounds(0, 0, ResultsTree.Images.Width,
    ResultsTree.Images.Height);
  Card.IdentityIcon.Hint := MemberClassificationText(GroupIndex, MemberIndex);
  Card.IdentityIcon.Visible := True;
  Card.IdentityIcon.BringToFront;
end;

procedure TFormSession.PositionPreviewIdentityIcon(Card: TPreviewCard);
var
  IconHeight, IconLeft, IconTop, IconWidth, Inset, RenderHeight,
    RenderWidth: Integer;
  PictureRect: TRect;
  Scale: Double;
begin
  if not Assigned(Card) or (Card.Image.Width <= 0) or
    (Card.Image.Height <= 0) then
    Exit;
  Inset := MulDiv(6, CurrentPPI, 96);
  PictureRect := Rect(Card.Image.Left, Card.Image.Top,
    Card.Image.Left + Card.Image.Width, Card.Image.Top + Card.Image.Height);
  if Assigned(Card.Image.Picture.Graphic) and
    not Card.Image.Picture.Graphic.Empty and
    (Card.Image.Picture.Width > 0) and (Card.Image.Picture.Height > 0) then
  begin
    Scale := Min(Card.Image.Width / Card.Image.Picture.Width,
      Card.Image.Height / Card.Image.Picture.Height);
    RenderWidth := Max(1, Round(Card.Image.Picture.Width * Scale));
    RenderHeight := Max(1, Round(Card.Image.Picture.Height * Scale));
    PictureRect := Rect(
      Card.Image.Left + (Card.Image.Width - RenderWidth) div 2,
      Card.Image.Top + (Card.Image.Height - RenderHeight) div 2,
      Card.Image.Left + (Card.Image.Width + RenderWidth) div 2,
      Card.Image.Top + (Card.Image.Height + RenderHeight) div 2);
  end;

  if not Card.IdentityIcon.Visible or
    not Assigned(Card.IdentityIcon.Images) then
    Exit;
  IconWidth := Min(Card.IdentityIcon.Images.Width,
    Max(1, PictureRect.Width));
  IconHeight := Min(Card.IdentityIcon.Images.Height,
    Max(1, PictureRect.Height));
  IconLeft := PictureRect.Left +
    Min(Inset, Max(0, PictureRect.Width - IconWidth));
  IconTop := PictureRect.Top +
    Min(Inset, Max(0, PictureRect.Height - IconHeight));
  Card.IdentityIcon.SetBounds(IconLeft, IconTop, IconWidth, IconHeight);
  Card.IdentityIcon.BringToFront;
end;

function TFormSession.DisplayFullSizeMember(MemberIndex: Integer; PreserveExplicitNativeMode: Boolean): Boolean;
var
  Card: TPreviewCard;
  ClassificationText, InfoText: string;
  NativeSize: Boolean;
begin
  Result := False;
  if not Assigned(FFullSizeForm) or not Assigned(FFullSizeView) or (FSelectedGroup < 0) or (FSelectedGroup >= FGroups.Count) or (MemberIndex < 0) or (MemberIndex
    >= FPreviewCards.Count) then
    Exit;
  Card := FPreviewCards[MemberIndex];
  if (Card.MemberIndex < 0) or (Card.MemberIndex >= Length(FGroups[FSelectedGroup].Members)) then
    Exit;
  if not Assigned(Card.Image.Picture.Graphic) or Card.Image.Picture.Graphic.Empty then
    Exit;

  // A native view of an oversized image is an explicit zoom choice. Preserve
  // that choice while navigating; native display of a small image is simply
  // its normal initial mode and must not force the next large image to zoom.
  NativeSize := PreserveExplicitNativeMode and FFullSizeNative and ((FFullSizeView.Picture.Width > FFullSizeForm.ClientWidth) or (FFullSizeView.Picture.Height >
    FFullSizeForm.ClientHeight));

  FFullSizeMemberIndex := MemberIndex;
  FFullSizeView.Picture.Assign(Card.Image.Picture);
  FFullSizeView.Hint := Card.Caption.Hint;
  FFullSizeForm.Caption := Card.Caption.Hint;
  FSelectedMember := Card.MemberIndex;
  UpdatePreviewSelection;

  NativeSize := NativeSize or ((FFullSizeView.Picture.Width <= FFullSizeForm.ClientWidth) and (FFullSizeView.Picture.Height <= FFullSizeForm.ClientHeight));
  SetFullSizeMode(NativeSize);
  ClassificationText := MemberClassificationText(FSelectedGroup,
    Card.MemberIndex);
  InfoText := Format(rsFullSizePositionFmt,
    [VisibleGroupOrdinal(FSelectedGroup), Card.MemberIndex + 1,
     Length(FGroups[FSelectedGroup].Members), ClassificationText]) +
    sLineBreak + Card.InfoText;
  FFullSizeView.ShowImageInfoOverlay(InfoText);
  Result := True;
end;

function TFormSession.NavigateFullSize(Direction: Integer): Boolean;
var
  Candidate: Integer;
begin
  Result := False;
  if not Assigned(FFullSizeForm) or (Direction = 0) then
    Exit;
  Candidate := FFullSizeMemberIndex + Direction;
  while (Candidate >= 0) and (Candidate < FPreviewCards.Count) do
  begin
    if DisplayFullSizeMember(Candidate, True) then
      Exit(True);
    Inc(Candidate, Direction);
  end;
end;

function TFormSession.NavigateFullSizeGroup(Direction: Integer): Boolean;
var
  Data: PNodeData;
  I, PreviousGroup, TargetGroup: Integer;
  Node: PVirtualNode;
begin
  Result := False;
  if not Assigned(FFullSizeForm) or (Direction = 0) then
    Exit;

  PreviousGroup := FSelectedGroup;
  NavigateToAdjacentGroup(Direction);
  Node := ResultsTree.FocusedNode;
  if not Assigned(Node) then
    Exit;
  Data := ResultsTree.GetNodeData(Node);
  if not Assigned(Data) then
    Exit;
  TargetGroup := Data.GroupIndex;
  if (TargetGroup < 0) or (TargetGroup >= FGroups.Count) or (TargetGroup = PreviousGroup) then
    Exit;

  // Virtual TreeView normally fires OnChange immediately. Keep the viewer
  // independent from that implementation detail and update previews here if
  // a delayed change notification has not done so yet.
  if FSelectedGroup <> TargetGroup then
    ShowNode(Node);
  FFullSizeMemberIndex := -1;
  for I := 0 to FPreviewCards.Count - 1 do
    if DisplayFullSizeMember(I, True) then
      Exit(True);
end;

procedure TFormSession.ToggleFullSizeSelection;
var
  Card: TPreviewCard;
  Data: PNodeData;
  FileName, OverlayText: string;
  IsChecked, PreviousUpdatingTree: Boolean;
  MemberIndex: Integer;
  Node: PVirtualNode;
begin
  if not Assigned(FFullSizeView) or (FSelectedGroup < 0) or (FSelectedGroup >= FGroups.Count) or (FFullSizeMemberIndex < 0) or (FFullSizeMemberIndex >=
    FPreviewCards.Count) then
    Exit;
  Card := FPreviewCards[FFullSizeMemberIndex];
  MemberIndex := Card.MemberIndex;
  if (MemberIndex < 0) or (MemberIndex >= Length(FGroups[FSelectedGroup].Members)) then
    Exit;

  FileName := FGroups[FSelectedGroup].Members[MemberIndex].Info.FileName;
  IsChecked := False;
  FChecked.TryGetValue(FileName, IsChecked);
  IsChecked := not IsChecked;
  FChecked.AddOrSetValue(FileName, IsChecked);

  // Keep the tree checkbox synchronized without running the checked-event
  // bookkeeping a second time.
  PreviousUpdatingTree := FUpdatingTree;
  FUpdatingTree := True;
  try
    Node := ResultsTree.GetFirst;
    while Assigned(Node) do
    begin
      Data := ResultsTree.GetNodeData(Node);
      if Assigned(Data) and (Data.Kind = nkFile) and (Data.GroupIndex = FSelectedGroup) and (Data.MemberIndex = MemberIndex) then
      begin
        if IsChecked then
          ResultsTree.CheckState[Node] := csCheckedNormal
        else
          ResultsTree.CheckState[Node] := csUncheckedNormal;
        Break;
      end;
      Node := ResultsTree.GetNext(Node);
    end;
  finally
    FUpdatingTree := PreviousUpdatingTree;
  end;

  SetModified(True);
  RefreshActionStates;
  UpdateCheckedSizeStatus;
  if IsChecked then
    OverlayText := rsFullSizeFileSelected
  else
    OverlayText := rsFullSizeFileDeselected;
  FFullSizeView.ShowSelectionOverlay(OverlayText, FullSizeOverlayDurationMs);
end;

procedure TFormSession.SetFullSizeMode(NativeSize: Boolean);
var
  Scale: Double;
  DisplayWidth, DisplayHeight: Integer;
begin
  if not Assigned(FFullSizeForm) or not Assigned(FFullSizeView) or not Assigned(FFullSizeView.Picture.Graphic) or (FFullSizeView.Picture.Width <= 0) or (FFullSizeView.Picture.Height
    <= 0) then
    Exit;
  FFullSizeNative := NativeSize;
  if NativeSize then
  begin
    DisplayWidth := FFullSizeView.Picture.Width;
    DisplayHeight := FFullSizeView.Picture.Height;
  end
  else
  begin
    Scale := Min(FFullSizeForm.ClientWidth / FFullSizeView.Picture.Width, FFullSizeForm.ClientHeight / FFullSizeView.Picture.Height);
    DisplayWidth := Max(1, Round(FFullSizeView.Picture.Width * Scale));
    DisplayHeight := Max(1, Round(FFullSizeView.Picture.Height * Scale));
  end;
  FFullSizeView.SetImageBounds((FFullSizeForm.ClientWidth - DisplayWidth) div 2, (FFullSizeForm.ClientHeight - DisplayHeight) div 2, DisplayWidth, DisplayHeight);
  if not NativeSize and FZoomCursorAvailable then
    FFullSizeView.Cursor := crImageZoomIn
  else if not NativeSize then
    FFullSizeView.Cursor := crHandPoint
  else if NativeSize and ((DisplayWidth > FFullSizeForm.ClientWidth) or (DisplayHeight > FFullSizeForm.ClientHeight)) then
    FFullSizeView.Cursor := crSizeAll
  else
    FFullSizeView.Cursor := crHandPoint;
end;

procedure TFormSession.FullSizeKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  case Key of
    VK_ESCAPE:
      begin
        Key := 0;
        CloseFullSize(True);
      end;
    VK_LEFT:
      begin
        Key := 0;
        if ssShift in Shift then
          NavigateFullSizeGroup(-1)
        else
          NavigateFullSize(-1);
      end;
    VK_RIGHT:
      begin
        Key := 0;
        if ssShift in Shift then
          NavigateFullSizeGroup(1)
        else
          NavigateFullSize(1);
      end;
    VK_SPACE:
      begin
        Key := 0;
        ToggleFullSizeSelection;
      end;
  end;
end;

procedure TFormSession.FullSizeMouseWheel(Sender: TObject; Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
begin
  if not Assigned(FFullSizeForm) or (WheelDelta = 0) then
    Exit;
  Handled := True;
  if WheelDelta > 0 then
  begin
    if ssShift in Shift then
      NavigateFullSizeGroup(-1)
    else
      NavigateFullSize(-1);
  end
  else
  begin
    if ssShift in Shift then
      NavigateFullSizeGroup(1)
    else
      NavigateFullSize(1);
  end;
end;

procedure TFormSession.FullSizeFormDestroy(Sender: TObject);
begin
  if Sender = FFullSizeForm then
  begin
    FFullSizeForm := nil;
    FFullSizeView := nil;
    FFullSizeClosing := False;
    FFullSizeNative := False;
    FFullSizeMemberIndex := -1;
  end;
end;

procedure TFormSession.FullSizeFormDeactivate(Sender: TObject);
begin
  CloseFullSize(True);
end;

function TFormSession.FullSizeImageContains(X, Y: Integer): Boolean;
begin
  Result := Assigned(FFullSizeView) and PtInRect(Rect(FFullSizeView.ImageLeft, FFullSizeView.ImageTop, FFullSizeView.ImageLeft + FFullSizeView.ImageWidth,
    FFullSizeView.ImageTop + FFullSizeView.ImageHeight), Point(X, Y));
end;

procedure TFormSession.SetFullSizeImagePosition(ALeft, ATop: Integer);
begin
  if not Assigned(FFullSizeView) then
    Exit;
  if FFullSizeView.ImageWidth <= FFullSizeForm.ClientWidth then
    ALeft := (FFullSizeForm.ClientWidth - FFullSizeView.ImageWidth) div 2
  else
    ALeft := EnsureRange(ALeft, FFullSizeForm.ClientWidth - FFullSizeView.ImageWidth, 0);
  if FFullSizeView.ImageHeight <= FFullSizeForm.ClientHeight then
    ATop := (FFullSizeForm.ClientHeight - FFullSizeView.ImageHeight) div 2
  else
    ATop := EnsureRange(ATop, FFullSizeForm.ClientHeight - FFullSizeView.ImageHeight, 0);
  FFullSizeView.SetPosition(ALeft, ATop);
end;

procedure TFormSession.FullSizeImageMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if not Assigned(FFullSizeView) then
    Exit;
  if Button = mbRight then
  begin
    CloseFullSize(True);
    Exit;
  end;
  if Button <> mbLeft then
    Exit;
  if not FullSizeImageContains(X, Y) then
  begin
    CloseFullSize(True);
    Exit;
  end;
  FPanning := True;
  FPanMoved := False;
  GetCursorPos(FPanStart);
  FPanImageStart := Point(FFullSizeView.ImageLeft, FFullSizeView.ImageTop);
  SetCapture(FFullSizeForm.Handle);
end;

procedure TFormSession.FullSizeImageMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  Current: TPoint;
  DX, DY: Integer;
begin
  if not FPanning or not Assigned(FFullSizeView) then
    Exit;
  GetCursorPos(Current);
  DX := Current.X - FPanStart.X;
  DY := Current.Y - FPanStart.Y;
  if (Abs(DX) > MulDiv(3, CurrentPPI, 96)) or (Abs(DY) > MulDiv(3, CurrentPPI, 96)) then
    FPanMoved := True;
  if FFullSizeNative then
    SetFullSizeImagePosition(FPanImageStart.X + DX, FPanImageStart.Y + DY);
end;

procedure TFormSession.FullSizeImageMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  WasMoved: Boolean;
begin
  if (Button <> mbLeft) or not FPanning then
    Exit;
  WasMoved := FPanMoved;
  FPanning := False;
  ReleaseCapture;
  if not WasMoved then
    if FFullSizeNative then
      CloseFullSize(True)
    else
      SetFullSizeMode(True);
end;

function TFormSession.FullSizeVisible: Boolean;
begin
  Result := Assigned(FFullSizeForm) and FFullSizeForm.Visible;
end;

function TFormSession.FullSizeUsesNativeDimensions: Boolean;
begin
  Result := Assigned(FFullSizeView) and FFullSizeNative and (FFullSizeView.ImageWidth = FFullSizeView.Picture.Width) and (FFullSizeView.ImageHeight =
    FFullSizeView.Picture.Height);
end;

function TFormSession.FullSizeUsesZoomCursor: Boolean;
begin
  Result := Assigned(FFullSizeView) and not FFullSizeNative and FZoomCursorAvailable and (FFullSizeView.Cursor = crImageZoomIn);
end;

procedure TFormSession.LoadPreview(Card: TPreviewCard; const Member: TGroupMember);
var
  Info: TImageInfo;
begin
  Info := Member.Info;
  Card.Image.Picture.Assign(nil);
  Card.IdentityIcon.Visible := False;
  Card.InfoText := Format(rsPreviewCaptionFmt,
    [ExtractFileName(Info.FileName), sLineBreak, Dimensions(Info),
     DpiText(Info), Member.QualityScore, sLineBreak,
     FileSizeText(Info.Bytes), FormatDateTime(rsDateTimeFormat, Info.Modified)]);
  Card.Caption.Caption := Card.InfoText;
  Card.Caption.Hint := Info.FileName + sLineBreak + QualityDetailsText(Member);
  Card.Image.Hint := Card.Caption.Hint;
  try
    LoadImagePreview(Info.FileName, Card.Image.Picture);
    UpdatePreviewIdentityIcon(Card, FSelectedGroup, Card.MemberIndex);
  except
    on E: Exception do
    begin
      Card.Image.Picture.Assign(nil);
      Card.Caption.Caption := Card.Caption.Caption + sLineBreak + rsPreviewUnavailable;
      Card.Caption.Hint := Info.FileName + sLineBreak + E.Message;
    end;
  end;
  PositionPreviewIdentityIcon(Card);
end;

procedure TFormSession.LayoutPreviews;
var
  Count, Cols, BestCols, Rows, Row, Col, Index, InRow: Integer;
  Gap, AvailableWidth, AvailableHeight, CardWidth, CardHeight, ImageWidth,
    ImageHeight: Integer;
  Scale, Score, BestScore: Double;
  Info: TImageInfo;
begin
  Count := FPreviewCards.Count;
  if (Count = 0) or (PreviewScroll.ClientWidth <= 0) or (PreviewScroll.ClientHeight <= 0) then
    Exit;
  Gap := MulDiv(8, CurrentPPI, 96);
  AvailableWidth := PreviewScroll.ClientWidth;
  AvailableHeight := PreviewScroll.ClientHeight;
  BestCols := 1;
  BestScore := -1;
  for Cols := 1 to Count do
  begin
    Rows := (Count + Cols - 1) div Cols;
    CardHeight := (AvailableHeight - (Rows + 1) * Gap) div Rows;
    Score := 0;
    Index := 0;
    for Row := 0 to Rows - 1 do
    begin
      InRow := Min(Cols, Count - Index);
      CardWidth := (AvailableWidth - (InRow + 1) * Gap) div InRow;
      for Col := 0 to InRow - 1 do
      begin
        Info := FGroups[FSelectedGroup].Members[Index].Info;
        ImageWidth := Max(1, CardWidth - Gap * 2);
        ImageHeight := Max(1, CardHeight - Gap * 2);
        Scale := Min(ImageWidth / Max(1, Info.Width), ImageHeight / Max(1, Info.Height));
        Score := Score + Info.Width * Scale * Info.Height * Scale;
        Inc(Index);
      end;
    end;
    if Score > BestScore then
    begin
      BestScore := Score;
      BestCols := Cols;
    end;
  end;

  Rows := (Count + BestCols - 1) div BestCols;
  CardHeight := Max(1, (AvailableHeight - (Rows + 1) * Gap) div Rows);
  Index := 0;
  for Row := 0 to Rows - 1 do
  begin
    InRow := Min(BestCols, Count - Index);
    CardWidth := Max(1, (AvailableWidth - (InRow + 1) * Gap) div InRow);
    for Col := 0 to InRow - 1 do
    begin
      FPreviewCards[Index].Panel.SetBounds(Gap + Col * (CardWidth + Gap), Gap + Row * (CardHeight + Gap), CardWidth, CardHeight);
      PositionPreviewIdentityIcon(FPreviewCards[Index]);
      Inc(Index);
    end;
  end;
end;

procedure TFormSession.UpdatePreviewSelection;
var
  I: Integer;
  Selected: Boolean;
begin
  for I := 0 to FPreviewCards.Count - 1 do
  begin
    Selected := I = FSelectedMember;
    FPreviewCards[I].Panel.Selected := Selected;
  end;
end;

function TFormSession.PreviewCardCount: Integer;
begin
  Result := FPreviewCards.Count;
end;

function TFormSession.PreviewCard(Index: Integer): TPreviewCard;
begin
  Result := FPreviewCards[Index];
end;

procedure TFormSession.SaveSessionToFile(const FileName: string);
var
  State: TSessionState;
  Selected: TList<string>;
  Pair: TPair<string, Boolean>;
  Thresholds: TComparisonThresholds;
begin
  State.Quality := FComparisonQuality;
  Thresholds := ComparisonQualityToThresholds(FComparisonQuality);
  State.PixelError := Thresholds.MaxRGBError;
  State.ScannedFiles := FScannedFileCount;
  State.Roots := PathsMemo.Lines.ToStringArray;
  State.Recursive := FRecursiveSearch;
  State.ShowSingletonGroups := FShowSingletonGroups;
  State.Groups := FGroups.ToArray;
  CaptureChecks;
  Selected := TList<string>.Create;
  try
    for Pair in FChecked do
      if Pair.Value then
        Selected.Add(Pair.Key);
    State.SelectedFiles := Selected.ToArray;
  finally
    Selected.Free;
  end;
  SaveSession(FileName, State);
end;

procedure TFormSession.LoadSessionFromFile(const FileName: string);
var
  State: TSessionState;
  G: TImageGroup;
  S: string;
begin
  if Assigned(FWorker) then
    raise EInvalidOperation.Create(rsStopScanBeforeLoading);
  State := LoadSession(FileName);
  if (State.Quality < MinComparisonQuality) or (State.Quality > MaxComparisonQuality) or (State.ScannedFiles < 0) then
    raise EConvertError.Create(rsInvalidSavedCriteria);
  PathsMemo.Lines.BeginUpdate;
  try
    PathsMemo.Lines.Clear;
    for S in State.Roots do
      PathsMemo.Lines.Add(S);
  finally
    PathsMemo.Lines.EndUpdate;
  end;
  SetSearchOptions(State.Quality, State.Recursive);
  SetShowSingletonGroups(State.ShowSingletonGroups);
  FScannedFileCount := State.ScannedFiles;
  FGroups.Clear;
  FMetricReferences.Clear;
  for G in State.Groups do
    FGroups.Add(G);
  if FSortColumn = 0 then
    SortGroupsBySize(FSortAscending)
  else if FSortColumn > 0 then
    SortMembers(FSortColumn, FSortAscending);
  FChecked.Clear;
  for S in State.SelectedFiles do
    FChecked.AddOrSetValue(S, True);
  FErrors.Clear;
  ClearPreviews;
  BuildTree(False);
  if Assigned(ResultsTree.FocusedNode) then
    ShowNode(ResultsTree.FocusedNode);
  RefreshActionStates;
  ResultsLabel.Caption := Format(rsSessionLoadedResultsFmt, [VisibleGroupCount, VisibleFileCount]);
  StatusProgress.Style := pbstNormal;
  SetProgressVisible(False);
  if FScannedFileCount > 0 then
  begin
    StatusProgress.Max := FScannedFileCount;
    StatusProgress.Position := FScannedFileCount;
    StatusProgress.Hint := Format(rsSessionImagesHintFmt, [FScannedFileCount]);
  end
  else
  begin
    StatusProgress.Max := 100;
    StatusProgress.Position := 0;
    StatusProgress.Hint := rsSessionCountUnavailable;
  end;
  SetStatusMessage(Format(rsSessionStatusFmt, [FScannedFileCount, VisibleGroupCount, VisibleFileCount]));
  RefreshActionStates;
end;

procedure TFormSession.PreviewPanelResize(Sender: TObject);
begin
  if Assigned(FPreviewCards) then
    LayoutPreviews;
end;

procedure TFormSession.ActionShowErrorsExecute(Sender: TObject);
var
  Dialog: TForm;
  Memo: TMemo;
begin
  Dialog := TForm.CreateNew(Self);
  try
    Dialog.Caption := rsReadErrorsCaption;
    Dialog.Position := poOwnerFormCenter;
    Dialog.Width := 800;
    Dialog.Height := 400;
    Memo := TMemo.Create(Dialog);
    Memo.Parent := Dialog;
    Memo.Align := alClient;
    Memo.ReadOnly := True;
    Memo.ScrollBars := ssBoth;
    Memo.WordWrap := False;
    Memo.Lines.Assign(FErrors);
    Dialog.ShowModal;
  finally
    Dialog.Free;
  end;
end;

function TFormSession.PrepareForClose: Boolean;
var
  FileName: string;
  DialogResult: TModalResult;
begin
  if FCloseApproved then
    Exit(True);
  Result := False;
  if IsBusy then
    Exit;
  if not FModified then
  begin
    FCloseApproved := True;
    Exit(True);
  end;

  DialogResult := MessageDlg(Format(rsSaveChangesPromptFmt, [Caption]), mtConfirmation, [mbYes, mbNo, mbCancel], 0);
  case DialogResult of
    mrYes:
      begin
        FileName := FSessionFileName;
        if FileName = '' then
        begin
          SaveSessionDialog.FileName := ChangeFileExt(Caption, '.idup');
          if not SaveSessionDialog.Execute(Handle) then
            Exit;
          FileName := SaveSessionDialog.FileName;
        end;
        try
          SaveDocument(FileName);
        except
          on E: Exception do
          begin
            MessageDlg(Format(rsSessionSaveErrorFmt, [sLineBreak, E.Message]), mtError, [mbOK], 0);
            Exit;
          end;
        end;
      end;
    mrNo:
      ;
  else
    Exit;
  end;
  FCloseApproved := True;
  Result := True;
end;

procedure TFormSession.CancelPreparedClose;
begin
  FCloseApproved := False;
end;

procedure TFormSession.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := False;
  if FDeleting then
    Exit;
  if Assigned(FWorker) then
  begin
    FClosePending := True;
    ActionStopScan.Execute;
    Exit;
  end;
  FClosePending := False;
  CanClose := PrepareForClose;
  if CanClose then
    FCloseApproved := False;
end;

procedure TFormSession.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TFormSession.InitializeUntitled(const ACaption: string);
begin
  FSessionFileName := '';
  Caption := ACaption;
  SetModified(False);
end;

procedure TFormSession.InitializeSearchFolder(const Folder: string);
begin
  PathsMemo.Lines.BeginUpdate;
  try
    PathsMemo.Clear;
    PathsMemo.Lines.Add(ExpandFileName(Folder));
  finally
    PathsMemo.Lines.EndUpdate;
  end;
  SetModified(True);
  RefreshActionStates;
end;

procedure TFormSession.LoadDocument(const FileName: string);
begin
  BeginLongOperation;
  try
    LoadSessionFromFile(FileName);
    FSessionFileName := ExpandFileName(FileName);
    Caption := ExtractFileName(FSessionFileName);
    SetModified(False);
    SetStatusMessage(Format(rsSessionLoadedFileFmt, [FSessionFileName, FScannedFileCount]));
    if Application.MainForm is TFormMain then
      TFormMain(Application.MainForm).RegisterRecentSessionFile(FSessionFileName);
  finally
    EndLongOperation;
  end;
end;

procedure TFormSession.SaveDocument(const FileName: string);
begin
  BeginLongOperation;
  try
    SaveSessionToFile(FileName);
    FSessionFileName := ExpandFileName(FileName);
    Caption := ExtractFileName(FSessionFileName);
    SetModified(False);
    SetStatusMessage(Format(rsSessionSavedFmt, [FSessionFileName]));
    if Application.MainForm is TFormMain then
      TFormMain(Application.MainForm).RegisterRecentSessionFile(FSessionFileName);
  finally
    EndLongOperation;
  end;
end;

function TFormSession.CanSaveDocument: Boolean;
begin
  Result := not IsBusy and HasSessionContent;
end;

function TFormSession.IsBusy: Boolean;
begin
  Result := Assigned(FWorker) or FDeleting;
end;

end.

