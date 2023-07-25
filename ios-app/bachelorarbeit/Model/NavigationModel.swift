import Foundation

//TODO: Umschreiben um Usable für SideBar zu machen
struct NavigationItem: Identifiable{
    let id: String = UUID().uuidString
    let label: String
    let systemImage: String
    let value: String?
    let action: ()?
}

var items: [NavigationItem] = [
    NavigationItem(label: "Augmented Reality", systemImage: "arkit", value: "Augmented Reality", action: nil),
    NavigationItem(label: "Gallery", systemImage: "photo.on.rectangle.angled", value: "Gallery", action: nil),
    NavigationItem(label: "Neue Generative KI", systemImage: "plus.square.fill", value: nil, action: nil),
    NavigationItem(label: "Neue Photogrammmetrie", systemImage: "plus.square.fill", value: nil, action: nil),
    NavigationItem(label: "Neuer Import", systemImage: "plus.square.fill", value: nil, action: nil)
]
