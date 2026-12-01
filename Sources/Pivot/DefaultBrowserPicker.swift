import SwiftUI

struct DefaultBrowserPicker: View {
    let browsers: [Browser]
    @Binding var selection: String?

    var body: some View {
        Picker("Default browser", selection: $selection) {
            Text("Always ask").tag(String?.none)
            ForEach(browsers) { browser in
                Label {
                    Text(verbatim: browser.name)
                } icon: {
                    Image(nsImage: browser.smallIcon)
                }
                .tag(Optional(browser.id))
            }
        }
    }
}
