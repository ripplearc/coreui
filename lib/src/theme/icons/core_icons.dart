import 'icon_data.dart';
import 'material_icons.dart';
import 'svg_icons.dart';

/// Main icon class that combines both Material and SVG icons
/// https://www.figma.com/design/vugaGpii5HfgEQHPbrS3mU/Construculator-Visual-Design?node-id=4-173&t=zZdz9haSNp4XklEm-4
class CoreIcons {
  // Brand & Services (SVG)
  /// Microsoft logo. Used by the app's Microsoft sign-in button.
  static const microsoft = CoreIconData.svg(CoreSvgIcons.microsoft);

  /// OneDrive logo. Used by the app's export settings.
  static const onedrive = CoreIconData.svg(CoreSvgIcons.onedrive);

  /// Dropbox logo. Used by the app's export settings.
  static const dropbox = CoreIconData.svg(CoreSvgIcons.dropbox);

  /// Google Drive logo. Used by the app's export settings.
  static const googleDrive = CoreIconData.svg(CoreSvgIcons.googleDrive);

  /// Google logo. Used by the app's Google sign-in button.
  static const google = CoreIconData.svg(CoreSvgIcons.google);

  /// Facebook logo.
  static const facebook = CoreMaterialIcons.facebook;

  // Math & Calculation (SVG)
  /// Calculator with a display and keys. Used by the app's favorite calculation
  /// card.
  static const calculate = CoreIconData.svg(CoreSvgIcons.calculate);

  /// Calculator with a plus sign. Used by the calculator button of
  /// [CoreBottomNavBar].
  static const calculator = CoreIconData.svg(CoreSvgIcons.calculator);

  /// Division sign (÷). Used by the keyboard's divide key.
  static const divide = CoreIconData.svg(CoreSvgIcons.divide);

  /// Plus, slash and minus signs (+/−).
  static const plusMinus = CoreIconData.svg(CoreSvgIcons.plusMinus);

  /// Slash (/). Used by the keyboard's slash unit key.
  static const slash = CoreIconData.svg(CoreSvgIcons.slash);

  /// Letter C. Used by the keyboard's Clear all key.
  static const cChar = CoreIconData.svg(CoreSvgIcons.cChar);

  /// Plus sign (+). Used by the keyboard's add key.
  static const addOperator = CoreIconData.svg(CoreSvgIcons.add);

  /// Minus sign (−). Used by the keyboard's subtract key.
  static const subtractOperator = CoreIconData.svg(CoreSvgIcons.minus);

  /// Multiplication sign (×). Used by the keyboard's multiply key.
  static const multiplyOperator = CoreIconData.svg(CoreSvgIcons.multiplication);

  /// Percent sign (%). Used by the keyboard's percent key.
  static const percentOperator = CoreIconData.svg(CoreSvgIcons.percentage);

  // Navigation (Material)
  /// Arrow pointing left, with a long line. Used by the app's cost estimation
  /// details page.
  static const backspaceLeft = CoreMaterialIcons.backspaceLeft;

  /// Chevron pointing right. Used by the month selector and the dimension card.
  static const arrowRight = CoreMaterialIcons.arrowRight;

  /// Chevron pointing left. Used by the back button of [CoreSheetHeader].
  static const arrowLeft = CoreMaterialIcons.arrowLeft;

  /// Chevron pointing up. Used by the suggestion area's toggle button.
  static const arrowUp = CoreMaterialIcons.arrowUp;

  /// Chevron pointing down. Used by [CoreDetailsRow] and the single item
  /// selector.
  static const arrowDown = CoreMaterialIcons.arrowDown;

  /// Small filled triangle pointing down. Used by the text field's dropdown and
  /// the filter chip.
  static const arrowDropDown = CoreMaterialIcons.arrowDropDown;

  /// Small filled triangle pointing up.
  static const arrowDropUp = CoreMaterialIcons.arrowDropUp;

  /// Two chevrons pointing together. Used by the geometry area's dimensions
  /// section, to fold it.
  static const unfoldLess = CoreMaterialIcons.unfoldLess;

  /// Two chevrons pointing apart. Used by the geometry area's dimensions
  /// section, to unfold it.
  static const unfoldMore = CoreMaterialIcons.unfoldMore;

  /// Three dots in a column. Used by the keyboard's More key.
  static const moreVert = CoreMaterialIcons.moreVert;

  /// Three dots in a row.
  static const moreHoriz = CoreMaterialIcons.moreHoriz;

  // Actions
  /// Plus sign (+). Used by the geometry area's sizes header.
  static const add = CoreMaterialIcons.add;

  /// Minus sign (−).
  static const minus = CoreMaterialIcons.minus;

  /// Pencil. Used by the size card and the display area's value section.
  static const edit = CoreMaterialIcons.edit;

  /// Two arrows pointing left and right. Used by the toggle key in the display
  /// area's value section.
  static const swapHorizontal = CoreMaterialIcons.swapHorizontal;

  /// Trash can. Used by the size card and the sizes table.
  static const delete = CoreIconData.svg(CoreSvgIcons.delete); // SVG version

  /// Page with a pencil.
  static const rename = CoreIconData.svg(CoreSvgIcons.rename); // SVG version

  /// Cross in a circle. Used by [CoreChip] and the input chip, to remove a
  /// chip.
  static const close = CoreMaterialIcons.close;

  /// Magnifying glass. Used by [CoreSearchBox] and [CoreSearchRowItem].
  static const search = CoreMaterialIcons.search;

  /// Circular arrow.
  static const refresh = CoreMaterialIcons.refresh;

  /// Gear. Used by the app's project details button.
  static const settings = CoreMaterialIcons.settings;

  /// Arrow pointing down onto a line.
  static const download = CoreMaterialIcons.download;

  /// Share sign of three linked dots. Used by the app's estimate actions sheet.
  static const share = CoreMaterialIcons.share;

  /// Two stacked pages. Used by the app's estimate actions sheet.
  static const copy = CoreMaterialIcons.copy;

  /// Backspace key shape with a cross. Used by the keyboard's Delete key.
  static const backSpace = CoreMaterialIcons.backSpace;

  /// Box with an arrow pointing out.
  static const launch = CoreMaterialIcons.launch;

  /// Page with a magnifying glass.
  static const plagiarism = CoreMaterialIcons.plagiarism;

  // Status
  /// Letter i in a circle. Used by [Toast] and the underline field message.
  static const info = CoreMaterialIcons.info;

  /// Exclamation mark in a triangle. Used by the warning [Toast].
  static const warning = CoreMaterialIcons.warning;

  /// Exclamation mark in a circle. Used by [Toast], the text field and the
  /// underline field message.
  static const error = CoreMaterialIcons.error;

  /// Tick in a circle. Used by the success [Toast].
  static const success = CoreMaterialIcons.success;

  /// Question mark in a circle.
  static const help = CoreMaterialIcons.help;

  // Communication
  /// Envelope. Used by the app's email sign-in button.
  static const email = CoreMaterialIcons.email;

  /// Speech bubble with three dots.
  static const message = CoreMaterialIcons.message;

  /// Bell. Used by the app's notification button.
  static const notification = CoreMaterialIcons.notification;

  /// Mobile phone. Used by the app's phone sign-in button.
  static const phone = CoreIconData.svg(CoreSvgIcons.phone); // SVG version

  // Files & Media
  /// Page with a folded corner. Used by the geometry area's attachments
  /// section.
  static const file = CoreMaterialIcons.file;

  /// Picture with mountains. Used by the geometry area's attachments section.
  static const image = CoreMaterialIcons.image;

  /// Camera body with a round lens, in outline.
  static const camera = CoreMaterialIcons.camera;

  // Interface
  /// House. Used by the app's dashboard and project cards.
  static const home = CoreIconData.svg(CoreSvgIcons.home);

  /// Plus, minus, times and equals signs in a box. Used by the app's bottom
  /// navigation.
  static const calculation = CoreIconData.svg(CoreSvgIcons.calculation);

  /// List with bullets in a box. Used by the app's estimate actions sheet.
  static const list = CoreMaterialIcons.list;

  /// Grid of six dots, a drag handle. Used by the size card, to drag it.
  static const dragIndicator = CoreMaterialIcons.dragIndicator;

  /// Crossed-out picture box.
  static const placeholder = CoreIconData.svg(CoreSvgIcons.placeholder);

  /// Illustration of empty estimate cards. Used by the app's empty estimates
  /// screen.
  static const emptyEstimation = CoreIconData.svg(CoreSvgIcons.emptyEstimation);

  // User Management
  /// Head and shoulders of one person, in outline.
  static const person = CoreMaterialIcons.person;

  /// Two people, outline: an outlined person in front of a solid one.
  static const people = CoreMaterialIcons.people;

  /// Person with a plus sign. Used by the app's project actions.
  static const personAdd = CoreMaterialIcons.personAdd;

  /// Two people, outline: an outlined person in front of a solid one, the
  /// same shape as [people].
  static const members = CoreIconData.svg(CoreSvgIcons.members);

  // Security
  /// Closed padlock. Used by the app's estimate actions sheet.
  static const lock = CoreMaterialIcons.lock;

  /// Open padlock. Used by the app's estimate actions sheet.
  static const unlock = CoreMaterialIcons.unlock;

  // Date & Time
  /// Calendar page. Used by the app's project and estimate cards.
  static const calendar = CoreIconData.svg(CoreSvgIcons.calendar);

  /// Clock with an arrow going back. Used by [CoreSearchRowItem] and remembered
  /// suggestions.
  static const history = CoreMaterialIcons.history;

  // Business
  /// Stack of banknotes. Used by the app's estimate cards and bottom
  /// navigation.
  static const cost = CoreIconData.svg(CoreSvgIcons.cost);

  // Missed icons
  /// Box with a dotted copy behind it.
  static const tabDuplicate = CoreIconData.svg(CoreSvgIcons.tabDuplicate);

  /// Percent sign (%).
  static const percent = CoreMaterialIcons.percent;

  /// Plain cross (×). Used by [Toast], [CoreSearchBox] and the history panel,
  /// to close or clear.
  static const cross = CoreMaterialIcons.cross;

  /// Chain link.
  static const link = CoreMaterialIcons.link;

  /// Ticked check box. Used by [CoreCheckRowItem] and [CoreMultiSelectSheet],
  /// for a ticked row.
  static const check = CoreMaterialIcons.check;

  /// Empty check box. Used by [CoreCheckRowItem] and [CoreMultiSelectSheet],
  /// for an unticked row.
  static const checkBlank = CoreMaterialIcons.checkBlank;

  /// Tick in a circle. Used by the app's sign-up and code screens.
  static const checkCircle = CoreMaterialIcons.checkCircle;

  /// Heart outline. Used by the app's estimate actions sheet.
  static const favorite = CoreMaterialIcons.favorite;

  /// Open eye. Used by the app's password fields, while the password is
  /// visible.
  static const eye = CoreMaterialIcons.eye;

  /// Eye with a line through it. Used by the app's password fields, while the
  /// password is hidden.
  static const eyeOff = CoreMaterialIcons.eyeOff;

  /// Apple logo. Used by the app's Apple sign-in button.
  static const apple = CoreMaterialIcons.apple;

  /// Calculator with math signs.
  static const mathOperations = CoreMaterialIcons.mathOperations;

  /// Page with a magnifying glass. Used by the app's search results.
  static const fileSearch = CoreMaterialIcons.fileSearch;

  /// Page with a pencil. Used by the app's estimate actions sheet.
  static const editDocument = CoreIconData.svg(CoreSvgIcons.editDocument);

  /// Blank page with a folded corner.
  static const emptyFile = CoreMaterialIcons.emptyFile;

  /// Speech bubble with a plus sign.
  static const addComment = CoreMaterialIcons.addComment;

  /// Selected radio button. Used by the app's radio rows, for the chosen
  /// option.
  static const radioChecked = CoreMaterialIcons.radioChecked;

  /// Empty radio button. Used by the app's radio rows, for an option not
  /// chosen.
  static const radio = CoreMaterialIcons.radio;

  /// Check box with a dash.
  static const indeterminateCheckBox = CoreMaterialIcons.indeterminateCheckBox;

  /// Dollar sign ($). Used by the app's labour cost form.
  static const dollar = CoreMaterialIcons.dollar;

  /// Cloud with a line through it.
  static const cloudOff = CoreMaterialIcons.cloudOff;

  /// Play triangle in a circle.
  static const play = CoreMaterialIcons.play;

  /// Camera with switching arrows.
  static const cameraSwitch = CoreMaterialIcons.cameraSwitch;

  /// Circle with a line through it.
  static const block = CoreMaterialIcons.block;

  /// Plain tick (✓). Used by [Toast] and the option rows, for the chosen item.
  static const checkMark = CoreMaterialIcons.checkMark;

  /// The check drawn for 12 dp (`Ic_Check_12x12`): one filled shape. From
  /// 20 dp up use [checkMark].
  static const check12 = CoreIconData.svg(CoreSvgIcons.check12);

  /// Hash sign (#).
  static const tag = CoreIconData.svg(CoreSvgIcons.tag);

  /// Shield with a tick.
  static const verified = CoreMaterialIcons.verified;

  /// Page with a plus sign.
  static const addFile = CoreMaterialIcons.addFile;

  /// Page with text lines.
  static const docs = CoreIconData.svg(CoreSvgIcons.docs);

  // Splash & Animation
  /// First frame of the splash animation.
  static const splashFirstState =
      CoreIconData.svg(CoreSvgIcons.splashFirstState);

  /// Second frame of the splash animation.
  static const splashSecondState =
      CoreIconData.svg(CoreSvgIcons.splashSecondState);

  /// Third frame of the splash animation.
  static const splashThirdState =
      CoreIconData.svg(CoreSvgIcons.splashThirdState);

  // AI Toggle Icons
  /// Sparkle stars, for AI. Used by the AI side of the suggestion area's AI
  /// toggle.
  static const stars = CoreIconData.svg(CoreSvgIcons.stars);

  /// Ruler. Used by the conversions side of the AI toggle and the conversions
  /// tag.
  static const ruler = CoreIconData.svg(CoreSvgIcons.ruler);
}
