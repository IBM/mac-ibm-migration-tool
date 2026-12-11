//
//  ExclusionRulesSheet.swift
//  IBM Data Shift
//
//  Created by Simone Martorelli on 20/05/2026.
//  © Copyright IBM Corp. 2023, 2026
//  SPDX-License-Identifier: Apache2.0
//

import SwiftUI

/// A sheet listing every rule that can leave an item out of the migration: excluded paths,
/// explicitly allowed paths, excluded file extensions and excluded file name prefixes.
/// The values come from `AppContext`, so they include both the built-in defaults and the
/// ones delivered through the configuration profile.
struct ExclusionRulesSheet: View {
    
    // MARK: - Environment Variables
    
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - Private Constants
    
    /// Paths excluded from the migration, abbreviated with `~` when inside the home folder.
    private let excludedPaths: [String] = ExclusionRulesSheet.displayPaths(from: AppContext.urlExclusionList)
    /// Paths that are included even if they're inside an excluded path.
    private let allowedPaths: [String] = ExclusionRulesSheet.displayPaths(from: AppContext.explicitAllowList)
    /// File extensions excluded from the migration.
    private let excludedExtensions: [String] = AppContext.excludedFileExtensions.map { ".\($0)" }
    /// File names (or file name prefixes) excluded from the migration.
    private let excludedNames: [String] = AppContext.excludedFilePrefixes
    
    // MARK: - Views
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text("exclusion.rules.sheet.description")
                        .customFont(.body)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    sectionView(title: "exclusion.rules.sheet.paths.section", items: excludedPaths)
                    sectionView(title: "exclusion.rules.sheet.allowed.section", items: allowedPaths)
                    sectionView(title: "exclusion.rules.sheet.extensions.section", items: excludedExtensions)
                    sectionView(title: "exclusion.rules.sheet.names.section", items: excludedNames)
                    Text("exclusion.rules.sheet.always.skipped.footnote")
                        .customFont(.footnote, weight: .regular)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(20)
            }
            .frame(maxHeight: 500)
        }
        .frame(width: 500)
    }
    
    // MARK: - Subviews
    
    /// Header with title and close button.
    private var headerView: some View {
        HStack {
            Text("exclusion.rules.sheet.title")
                .customFont(.title3, weight: .semibold)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Button(action: {
                dismiss()
            }, label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.secondary)
                    .symbolRenderingMode(.hierarchical)
            })
            .buttonStyle(.plain)
            .accessibilityLabel("migration.option.detail.close")
            .keyboardShortcut(.cancelAction)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
    
    /// A titled list of rules. Shows a placeholder when there are none.
    private func sectionView(title: LocalizedStringKey, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .customFont(.body, weight: .semibold)
                .foregroundColor(.secondary)
                .textCase(.uppercase)
                .accessibilityAddTraits(.isHeader)
            if items.isEmpty {
                Text("exclusion.rules.sheet.empty.section")
                    .customFont(.body)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 12)
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                        Text(verbatim: item)
                            .font(.system(.body, design: .monospaced))
                            .textSelection(.enabled)
                            .lineLimit(2)
                            .truncationMode(.middle)
                            .padding(.horizontal, 12)
                    }
                }
            }
        }
    }
    
    // MARK: - Private Methods
    
    /// Converts a list of URLs into user-facing paths, abbreviating the home folder with `~`.
    private static func displayPaths(from urls: [URL?]) -> [String] {
        return urls.compactMap { $0 }.map { ($0.path as NSString).abbreviatingWithTildeInPath }
    }
}

#Preview {
    ExclusionRulesSheet()
}
