import SwiftUI

enum ContainerStyle: String, CaseIterable {
    case list = "List (broken)"
    case vstack = "VStack (works)"
}

struct ContentView: View {
    @State private var style: ContainerStyle = .list
    @State private var isTargeted = false
    @State private var lastDropped: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Container", selection: $style) {
                    ForEach(ContainerStyle.allCases, id: \.self) { s in
                        Text(s.rawValue).tag(s)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                switch style {
                case .list:
                    ListReproView(isTargeted: $isTargeted, lastDropped: $lastDropped)
                case .vstack:
                    VStackReproView(isTargeted: $isTargeted, lastDropped: $lastDropped)
                }
            }
            .navigationTitle("dropDestination Bug")
        }
    }
}

// MARK: - Shared drop zone view (used in both List and VStack)

private struct DropZoneView: View {
    @Binding var isTargeted: Bool
    @Binding var lastDropped: String?

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.pink.opacity(0.3))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(isTargeted ? Color.blue : Color.clear, lineWidth: 4)
                )
            VStack(spacing: 4) {
                Text("Drop here")
                    .font(.headline)
                if let text = lastDropped {
                    Text("Last: \(text)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .frame(minHeight: 120)
        .dropDestination(for: String.self) { items, _ in
            lastDropped = items.first
            return true
        } isTargeted: { targeted in
            isTargeted = targeted
        }
    }
}

// MARK: - List (broken on iOS: dropDestination never called)

private struct ListReproView: View {
    @Binding var isTargeted: Bool
    @Binding var lastDropped: String?

    var body: some View {
        List {
            Section {
                Text("Drag this")
                    .font(.largeTitle)
                    .draggable("demo")
            }
            Section {
                DropZoneView(isTargeted: $isTargeted, lastDropped: $lastDropped)
            }
        }
    }
}

// MARK: - VStack (works: dropDestination is called)

private struct VStackReproView: View {
    @Binding var isTargeted: Bool
    @Binding var lastDropped: String?

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Drag this")
                    .font(.largeTitle)
                    .draggable("demo")

                DropZoneView(isTargeted: $isTargeted, lastDropped: $lastDropped)
            }
            .padding()
        }
    }
}

#Preview {
    ContentView()
}
