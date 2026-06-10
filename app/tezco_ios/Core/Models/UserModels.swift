import Foundation

/// Profile from GET /users/profile. All fields optional so empty `data: {}` response decodes.
struct UserProfile: Codable {
    let firstName: String?
    let lastName: String?
    let middleName: String?
    let dateOfBirth: String?
    let pinfl: String?
    let tax: String?
    let sex: String?
    let email: String?

    enum CodingKeys: String, CodingKey {
        case firstName = "first_name"
        case lastName = "last_name"
        case middleName = "middle_name"
        case dateOfBirth = "date_of_birth"
        case pinfl
        case tax
        case sex
        case email
    }
}
