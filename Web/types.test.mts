import {
  applyButton, applyField, applyStatus, badgeProps, buttonProps, closeDialog, createButton,
  createIcon, createIconButton, dialogProps, fieldProps, iconButtonProps, iconPaths, iconProps,
  inputProps, openDialog, statusProps, spinnerProps, applySpinner, filterButtonProps,
  type ButtonProps, type FieldProps, type IconProps, type SpinnerProps, type FilterButtonProps,
} from "./notelligent-ui.mjs";

const button: ButtonProps = buttonProps({ type: "submit", variant: "primary", disabled: true });
const nativeButton: HTMLButtonElement = createButton(document, "Apply", button);
applyButton(nativeButton, { variant: "secondary", size: "compact" });
const icon: IconProps = iconProps();
const path: string = iconPaths("close")[0]!;
const logoutPaths: string[] = iconPaths("logout");
const trashPaths: string[] = iconPaths("trash");
const downloadPaths: string[] = iconPaths("download");
const closeButton = createIconButton(document, { icon: "close", label: "Close", type: "button" });
const iconButton = iconButtonProps({ icon: "close", label: "Close" });
const filterButton: FilterButtonProps = filterButtonProps({ pressed: true, disabled: false, size: "compact" });
const svg: SVGSVGElement = createIcon(document, "plus");
const field: FieldProps = fieldProps({ id: "title", description: true, error: true, required: true });
const control = document.createElement("input");
applyField({ container: document.createElement("div"), label: document.createElement("label"), control, description: document.createElement("p"), error: document.createElement("p") }, { id: "title", description: true, error: true });
const input = inputProps({ invalid: true, describedBy: "hint" });
const status = statusProps({ tone: "error", urgency: "assertive" });
const badge = badgeProps({ tone: "success" });
applyStatus(document.createElement("p"), { urgency: "off" });
const namedSpinner: SpinnerProps = spinnerProps({ label: "Loading" });
const decorativeSpinner: SpinnerProps = spinnerProps({ decorative: true, className: "extra" });
const spinner: HTMLSpanElement = applySpinner(document.createElement("span"), { decorative: true });
const dialog = document.createElement("dialog");
const labelled = dialogProps({ labelledBy: "dialog-title", describedBy: "dialog-description" });
openDialog(dialog, { trigger: closeButton, initialFocus: nativeButton });
closeDialog(dialog, "cancel");
void [icon, path, logoutPaths, trashPaths, downloadPaths, iconButton, filterButton, svg, field, input, status, badge, namedSpinner, decorativeSpinner, spinner, labelled];

// @ts-expect-error Only native button types are permitted.
buttonProps({ type: "approve" });
// @ts-expect-error An icon-only button needs an accessible label.
iconButtonProps({ icon: "close" });
// @ts-expect-error Unknown icon names are rejected.
iconPaths("unknown");
// @ts-expect-error A filter needs its controlled pressed state.
filterButtonProps({});
// @ts-expect-error Filter buttons use a fixed native button type.
filterButtonProps({ pressed: true, type: "submit" });
// @ts-expect-error Pressed is a boolean.
filterButtonProps({ pressed: "true" });
// @ts-expect-error The field requires an input ID.
fieldProps({ description: true });
// @ts-expect-error A standalone spinner requires an accessible label.
spinnerProps({});
// @ts-expect-error A named spinner cannot also be decorative.
spinnerProps({ decorative: true, label: "Loading" });
// @ts-expect-error The decorative option must be explicitly true.
spinnerProps({ decorative: false });
// @ts-expect-error A dialog needs a label or label ID.
dialogProps({});
// @ts-expect-error A non-dialog cannot be opened.
openDialog(document.createElement("div"));
