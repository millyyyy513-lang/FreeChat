import Foundation
import Combine

struct ChatMessage: Identifiable, Codable {
    var id = UUID()
    var author: String
    var text: String
    var date = Date()
    var isMine: Bool
}

struct ChatChannel: Identifiable, Codable {
    var id = UUID()
    var name: String
    var messages: [ChatMessage] = []
}

struct ChatServer: Identifiable, Codable {
    var id = UUID()
    var name: String
    var symbol: String
    var channels: [ChatChannel]
}

@MainActor
final class ChatStore: ObservableObject {
    @Published var servers: [ChatServer] = [] { didSet { save() } }
    @Published var selectedServerID: UUID?
    @Published var selectedChannelID: UUID?
    @Published var displayName = "You" { didSet { saveProfile() } }

    private let storageKey = "freechat.servers.v1"
    private let nameKey = "freechat.displayName"

    init() {
        displayName = UserDefaults.standard.string(forKey: nameKey) ?? "You"
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode([ChatServer].self, from: data) {
            servers = saved
        } else {
            servers = [
                ChatServer(name: "Welcome Hub", symbol: "sparkles", channels: [
                    ChatChannel(name: "general", messages: [
                        ChatMessage(author: "FreeChat", text: "Welcome! Create a server or start chatting.", isMine: false),
                        ChatMessage(author: "FreeChat", text: "This starter app saves messages on this device.", isMine: false)
                    ]),
                    ChatChannel(name: "introductions")
                ]),
                ChatServer(name: "Gaming", symbol: "gamecontroller.fill", channels: [
                    ChatChannel(name: "chat"),
                    ChatChannel(name: "looking-for-group")
                ])
            ]
            selectedServerID = servers.first?.id
            selectedChannelID = servers.first?.channels.first?.id
        }
        if selectedServerID == nil { selectedServerID = servers.first?.id }
        if selectedChannelID == nil { selectedChannelID = selectedServer?.channels.first?.id }
    }

    var selectedServer: ChatServer? { servers.first { $0.id == selectedServerID } }
    var selectedChannel: ChatChannel? { selectedServer?.channels.first { $0.id == selectedChannelID } }
    var messages: [ChatMessage] { selectedChannel?.messages ?? [] }

    func select(server: ChatServer) {
        selectedServerID = server.id
        selectedChannelID = server.channels.first?.id
    }

    func select(channel: ChatChannel) { selectedChannelID = channel.id }

    func send(_ text: String) {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, let sid = selectedServerID,
              let cid = selectedChannelID,
              let si = servers.firstIndex(where: { $0.id == sid }),
              let ci = servers[si].channels.firstIndex(where: { $0.id == cid }) else { return }
        servers[si].channels[ci].messages.append(
            ChatMessage(author: displayName, text: cleaned, isMine: true)
        )
    }

    func addServer(name: String) {
        let cleaned = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }
        let server = ChatServer(name: cleaned, symbol: "person.3.fill",
                               channels: [ChatChannel(name: "general")])
        servers.append(server)
        select(server: server)
    }

    func addChannel(name: String) {
        let cleaned = name.lowercased().filter { $0.isLetter || $0.isNumber || $0 == "-" }
        guard !cleaned.isEmpty, let sid = selectedServerID,
              let si = servers.firstIndex(where: { $0.id == sid }) else { return }
        let channel = ChatChannel(name: cleaned)
        servers[si].channels.append(channel)
        selectedChannelID = channel.id
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(servers) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
    private func saveProfile() { UserDefaults.standard.set(displayName, forKey: nameKey) }
}
