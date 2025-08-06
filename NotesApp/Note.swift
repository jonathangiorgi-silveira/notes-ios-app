import Foundation

struct Note {
    let uuid: String
    let id: Int64
    let title: String
    let content: String?
    let createdAtMillis: Int64
    let updatedAtMillis: Int64
    let isDone: Bool
    
    init(title: String,
         content: String?,
         createdAtMillis: Int64,
         updatedAtMillis: Int64,
         uuid: String = "",
         id: Int64 = 0,
         isDone: Bool = false) {
        self.uuid = uuid
        self.title = title
        self.content = content
        self.createdAtMillis = createdAtMillis
        self.updatedAtMillis = updatedAtMillis
        self.id = id
        self.isDone = isDone
    }
}
