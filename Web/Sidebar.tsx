import type { ReactElement, ReactNode } from "react";
import { type ButtonProps, buttonProps } from "./notelligent-ui.mjs";

export interface SidebarItem<Id extends string> {
  id: Id;
  label: string;
  icon?: ReactNode;
}

export interface SidebarLayoutProps<Id extends string> {
  items: readonly SidebarItem<Id>[];
  current: Id;
  onNavigate: (id: Id) => void;
  navigationLabel: string;
  brand: ReactNode;
  accountName: string;
  accountDetail?: string;
  accountAction?: ReactNode;
  skipLabel: string;
  mainId: string;
  children: ReactNode;
}

const itemButton: ButtonProps = buttonProps({
  variant: "quiet",
  size: "compact",
  className: "nui-sidebar__item",
});

/** Include a focusable <main id={mainId} tabIndex={-1}> in children for the skip link. */
export function SidebarLayout<Id extends string>({
  items,
  current,
  onNavigate,
  navigationLabel,
  brand,
  accountName,
  accountDetail,
  accountAction,
  skipLabel,
  mainId,
  children,
}: SidebarLayoutProps<Id>): ReactElement {
  return (
    <div className="nui-sidebar-layout">
      <a className="nui-sidebar-skip nui-button nui-button--primary" href={`#${mainId}`}>
        {skipLabel}
      </a>
      <aside className="nui-sidebar">
        <div className="nui-sidebar__brand">{brand}</div>
        <nav className="nui-sidebar__nav" aria-label={navigationLabel}>
          {items.map(({ id, label, icon }) => (
            <button
              key={id}
              {...itemButton}
              aria-current={current === id ? "page" : undefined}
              onClick={() => onNavigate(id)}
            >
              {icon != null && <span className="nui-sidebar__icon" aria-hidden="true">{icon}</span>}
              {label}
            </button>
          ))}
        </nav>
        <div className="nui-sidebar__account">
          <div className="nui-sidebar__identity">
            <strong>{accountName}</strong>
            {accountDetail && <span className="nui-muted">{accountDetail}</span>}
          </div>
          {accountAction}
        </div>
      </aside>
      {children}
    </div>
  );
}
