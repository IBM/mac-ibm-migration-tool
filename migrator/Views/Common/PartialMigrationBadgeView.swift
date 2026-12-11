//
//  PartialMigrationBadgeView.swift
//  IBM Data Shift
//
//  Created by Simone Martorelli on 20/05/2026.
//  © Copyright IBM Corp. 2023, 2026
//  SPDX-License-Identifier: Apache2.0
//

import SwiftUI

/// The warning triangle shown on partially migrated folders.
/// Hovering it shows a custom tooltip (a popover that stays open while the pointer is over it)
/// with an explanation and a button opening the list of exclusion rules. The native `.help`
/// tooltip can't be used because it doesn't support interactive content.
struct PartialMigrationBadgeView: View {
    
    // MARK: - State Variables
    
    /// Whether the pointer is over the triangle.
    @State private var isHoveringBadge: Bool = false
    /// Whether the pointer is over the tooltip popover.
    @State private var isHoveringPopover: Bool = false
    /// Whether the tooltip popover is presented.
    @State private var showPopover: Bool = false
    /// Whether the exclusion rules sheet is presented.
    @State private var showRulesSheet: Bool = false
    /// Pending show/hide of the popover, used to debounce hover changes.
    @State private var visibilityTask: Task<Void, Never>?
    
    // MARK: - Views
    
    var body: some View {
        Image(systemName: "exclamationmark.triangle.fill")
            .resizable()
            .frame(width: 8, height: 8)
            .foregroundColor(.orange)
            .padding(4)
            .contentShape(Rectangle())
            .onHover { hovering in
                isHoveringBadge = hovering
                updatePopoverVisibility()
            }
            .onTapGesture {
                visibilityTask?.cancel()
                showPopover = true
            }
            .popover(isPresented: $showPopover, arrowEdge: .bottom) {
                popoverContent
            }
            .sheet(isPresented: $showRulesSheet) {
                ExclusionRulesSheet()
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("migration.partially.migrated.folder.tooltip")
            .accessibilityAddTraits(.isButton)
    }
    
    private var popoverContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("migration.partially.migrated.folder.tooltip")
                .customFont(.headline)
            Text("migration.partially.migrated.popover.message")
                .customFont(.body)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: {
                visibilityTask?.cancel()
                isHoveringPopover = false
                showPopover = false
                showRulesSheet = true
            }, label: {
                Text("migration.partially.migrated.popover.button")
                    .customFont(.body)
            })
            .buttonStyle(.link)
        }
        .padding(12)
        .frame(width: 280, alignment: .leading)
        .onHover { hovering in
            isHoveringPopover = hovering
            updatePopoverVisibility()
        }
    }
    
    // MARK: - Private Methods
    
    /// Shows the popover shortly after the pointer enters the triangle, and hides it shortly after
    /// the pointer leaves both the triangle and the popover, so the pointer can travel between them.
    private func updatePopoverVisibility() {
        visibilityTask?.cancel()
        let shouldShow = isHoveringBadge || isHoveringPopover
        guard shouldShow != showPopover else { return }
        visibilityTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: shouldShow ? 300_000_000 : 250_000_000)
            guard !Task.isCancelled else { return }
            showPopover = shouldShow
        }
    }
}

#Preview {
    PartialMigrationBadgeView()
        .padding(40)
}
