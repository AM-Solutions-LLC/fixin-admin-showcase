// Excerpt from fixin Admin's private source, shown for illustration. Trimmed in places.
// © 2026 AM Solutions, LLC. All rights reserved; see LICENSE in the repository root.

// ChecklistMerge.swift
// Merging two copies of the checklist that were edited independently.
//
// The Mac and the iPad both hold a full CoreMLChecklistDocument and either can
// be edited offline, so "last writer wins" on the whole document is wrong: tick
// five rows on the iPad and three on the Mac, and whichever syncs second would
// erase the other's work. Every CoreMLCheckMark already carries its own
// updatedAt, so the merge runs per (classifier, label) instead — each side keeps
// whichever mark was touched most recently, and both devices converge on the
// same result regardless of who syncs first.
//
// This is why unticking leaves a tombstone rather than deleting the mark. A
// deleted mark carries no timestamp, so the other device's older tick would
// simply come back. An unticked mark IS the tombstone: isChecked false, with the
// time it happened.

import Foundation

enum ChecklistMerge {

    /// Per-mark last-writer-wins. Commutative and idempotent: merge(a, b) and
    /// merge(b, a) produce the same document, and merging twice changes nothing.
    nonisolated static func merge(
        _ local: CoreMLChecklistDocument,
        _ remote: CoreMLChecklistDocument
    ) -> CoreMLChecklistDocument {
        var merged = local

        for (classifier, remoteLabels) in remote.entries {
            for (label, remoteMark) in remoteLabels {
                let localMark = local.entries[classifier]?[label]
                merged.entries[classifier, default: [:]][label] = winner(localMark, remoteMark)
            }
        }

        for (classifier, remoteMark) in remote.classifierMarks {
            merged.classifierMarks[classifier] = winner(local.classifierMarks[classifier], remoteMark)
        }

        merged.updatedAt = max(local.updatedAt, remote.updatedAt)
        merged.schemaVersion = max(local.schemaVersion, remote.schemaVersion)
        // The manifest version describes the taxonomy this device is running
        // against, not the data, so it is never taken from the other device.
        merged.manifestVersion = local.manifestVersion
        return merged
    }

    /// The newer mark wins. On an exact timestamp tie the choice has to be
    /// symmetric or the two devices would disagree forever, so it falls back to
    /// a total order over the content itself: a tick beats an untick, and past
    /// that the larger note string wins. Arbitrary, but identical on both sides.
    nonisolated private static func winner(
        _ local: CoreMLCheckMark?,
        _ remote: CoreMLCheckMark
    ) -> CoreMLCheckMark {
        guard let local else { return remote }

        if local.updatedAt > remote.updatedAt { return local }
        if remote.updatedAt > local.updatedAt { return remote }
        if local.isChecked != remote.isChecked { return local.isChecked ? local : remote }
        return local.note >= remote.note ? local : remote
    }
}
