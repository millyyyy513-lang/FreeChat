import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: ChatStore
    @State private var showingNewServer = false
    @State private var showingNewChannel = false
    @State private var showingProfile = false

    var body: some View {
        NavigationStack {
            HStack(spacing: 0) {
                serverRail
                channelPanel
                chatPanel
            }
            .background(Color.black)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showingNewServer) {
                NameEntrySheet(title: "Create a server", placeholder: "Server name", button: "Create") {
                    store.addServer(name: $0)
                }
                .presentationDetents([.medium])
            }
            .sheet(isPresented: $showingNewChannel) {
                NameEntrySheet(title: "Create a channel", placeholder: "channel-name", button: "Create") {
                    store.addChannel(name: $0)
                }
                .presentationDetents([.medium])
            }
            .sheet(isPresented: $showingProfile) {
                ProfileSheet()
                    .presentationDetents([.medium])
            }
        }
    }

    private var serverRail: some View {
        ScrollView {
            VStack(spacing: 12) {
                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.title2).foregroundStyle(.white)
                    .frame(width: 48, height: 48)
                    .background(Color.indigo, in: RoundedRectangle(cornerRadius: 16))
                ForEach(store.servers) { server in
                    Button { store.select(server: server) } label: {
                        Image(systemName: server.symbol)
                            .font(.title3)
                            .foregroundStyle(.white)
                            .frame(width: 46, height: 46)
                            .background(store.selectedServerID == server.id ? Color.indigo : Color(white: 0.18),
                                        in: RoundedRectangle(cornerRadius: 15))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(server.name)
                }
                Button { showingNewServer = true } label: {
                    Image(systemName: "plus")
                        .font(.title2.bold()).foregroundStyle(.green)
                        .frame(width: 46, height: 46)
                        .background(Color(white: 0.16), in: RoundedRectangle(cornerRadius: 15))
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 12)
        }
        .frame(width: 66)
        .background(Color(white: 0.07))
    }

    private var channelPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(store.selectedServer?.name ?? "FreeChat")
                .font(.headline).lineLimit(1)
                .padding(.top, 16)
            HStack {
                Text("TEXT CHANNELS")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.secondary)
                Spacer()
                Button { showingNewChannel = true } label: {
                    Image(systemName: "plus").font(.caption.bold())
                }
                .tint(.secondary)
            }
            ForEach(store.selectedServer?.channels ?? []) { channel in
                Button { store.select(channel: channel) } label: {
                    HStack(spacing: 7) {
                        Image(systemName: "number").font(.caption)
                        Text(channel.name).lineLimit(1)
                        Spacer(minLength: 0)
                    }
                    .font(.subheadline)
                    .foregroundStyle(store.selectedChannelID == channel.id ? .white : .secondary)
                    .padding(.vertical, 7)
                    .padding(.horizontal, 7)
                    .background(store.selectedChannelID == channel.id ? Color(white: 0.2) : .clear,
                                in: RoundedRectangle(cornerRadius: 6))
                }
                .buttonStyle(.plain)
            }
            Spacer()
            Button { showingProfile = true } label: {
                HStack {
                    Image(systemName: "person.crop.circle.fill").font(.title2)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(store.displayName).font(.caption.bold()).lineLimit(1)
                        Text("My profile").font(.system(size: 10)).foregroundStyle(.secondary)
                    }
                }
                .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            .padding(.bottom, 12)
        }
        .padding(.horizontal, 10)
        .frame(width: 158)
        .background(Color(white: 0.105))
    }

    private var chatPanel: some View {
        VStack(spacing: 0) {
            HStack {
                Image(systemName: "number").foregroundStyle(.secondary)
                Text(store.selectedChannel?.name ?? "Choose a channel")
                    .font(.headline)
                Spacer()
            }
            .padding()
            .background(Color(white: 0.09))
            Divider().overlay(Color.white.opacity(0.08))
            if store.selectedChannel == nil {
                ContentUnavailableView("No channel selected", systemImage: "bubble.left")
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 16) {
                            ForEach(store.messages) { message in
                                MessageRow(message: message)
                                    .id(message.id)
                            }
                        }
                        .padding(12)
                    }
                    .onChange(of: store.messages.count) { _, _ in
                        if let last = store.messages.last { proxy.scrollTo(last.id, anchor: .bottom) }
                    }
                }
            }
            MessageComposer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(white: 0.075))
    }
}

struct MessageRow: View {
    let message: ChatMessage
    var body: some View {
        HStack(alignment: .top, spacing: 9) {
            Circle().fill(message.isMine ? Color.teal : Color.indigo)
                .frame(width: 32, height: 32)
                .overlay(Text(String(message.author.prefix(1)).uppercased()).font(.caption.bold()))
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(message.author).font(.caption.bold()).foregroundStyle(message.isMine ? .teal : .white)
                    Text(message.date, style: .time).font(.system(size: 9)).foregroundStyle(.secondary)
                }
                Text(message.text).font(.subheadline).foregroundStyle(.white.opacity(0.9))
                    .textSelection(.enabled)
            }
            Spacer(minLength: 0)
        }
    }
}

struct MessageComposer: View {
    @EnvironmentObject private var store: ChatStore
    @State private var draft = ""
    var body: some View {
        HStack(alignment: .bottom, spacing: 8) {
            TextField("Message #\(store.selectedChannel?.name ?? "channel")", text: $draft, axis: .vertical)
                .lineLimit(1...4)
                .padding(11)
                .background(Color(white: 0.17), in: RoundedRectangle(cornerRadius: 12))
                .onSubmit(send)
            Button(action: send) {
                Image(systemName: "arrow.up.circle.fill").font(.title).foregroundStyle(.indigo)
            }
            .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(10)
        .background(Color(white: 0.09))
    }
    private func send() {
        store.send(draft)
        draft = ""
    }
}

struct NameEntrySheet: View {
    let title: String
    let placeholder: String
    let button: String
    let onSave: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    var body: some View {
        VStack(spacing: 18) {
            Text(title).font(.title2.bold())
            TextField(placeholder, text: $name)
                .textFieldStyle(.roundedBorder)
            Button(button) { onSave(name); dismiss() }
                .buttonStyle(.borderedProminent)
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            Spacer()
        }
        .padding(24)
        .background(Color(white: 0.08))
    }
}

struct ProfileSheet: View {
    @EnvironmentObject private var store: ChatStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "person.crop.circle.fill").font(.system(size: 54)).foregroundStyle(.indigo)
            Text("Your profile").font(.title2.bold())
            TextField("Display name", text: $name).textFieldStyle(.roundedBorder)
            Button("Save profile") { store.displayName = name.trimmingCharacters(in: .whitespaces).isEmpty ? "You" : name; dismiss() }
                .buttonStyle(.borderedProminent)
            Text("FreeChat starter • no subscriptions").font(.caption).foregroundStyle(.secondary)
            Spacer()
        }
        .padding(24)
        .background(Color(white: 0.08))
        .onAppear { name = store.displayName }
    }
}
