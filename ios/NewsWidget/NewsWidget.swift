import SwiftUI
import UIKit
import WidgetKit

// Home-screen widget «Хризотил КМ»: the latest news from chrysotile.kz.
// The widget loads the feed itself (no App Group needed), every ~30 minutes;
// the app additionally asks iOS to reload it after the feed refreshes.

private let feedURL = URL(
  string: "https://chrysotile.kz/wp-json/chrysotile/v1/feed?per_page=3"
)!
private let brandBlue = Color(red: 0x15 / 255, green: 0x42 / 255, blue: 0x87 / 255)

struct NewsItem: Identifiable {
  let id: Int
  let title: String
  let time: String
  let image: UIImage?

  var url: URL { URL(string: "chrysotile://open/post/\(id)")! }
}

struct NewsEntry: TimelineEntry {
  let date: Date
  let items: [NewsItem]
}

struct NewsProvider: TimelineProvider {
  func placeholder(in context: Context) -> NewsEntry {
    NewsEntry(date: Date(), items: [
      NewsItem(id: 0, title: "Свежие новости Житикары и региона", time: "12:00", image: nil),
      NewsItem(id: 0, title: "Хризотил КМ", time: "11:30", image: nil),
      NewsItem(id: 0, title: "Новости региона", time: "11:00", image: nil),
    ])
  }

  func getSnapshot(in context: Context, completion: @escaping (NewsEntry) -> Void) {
    if context.isPreview {
      completion(placeholder(in: context))
      return
    }
    Task { completion(NewsEntry(date: Date(), items: await loadItems())) }
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<NewsEntry>) -> Void) {
    Task {
      let items = await loadItems()
      let entry = NewsEntry(date: Date(), items: items)
      let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date())!
      completion(Timeline(entries: [entry], policy: .after(next)))
    }
  }

  private func loadItems() async -> [NewsItem] {
    var request = URLRequest(url: feedURL, timeoutInterval: 15)
    request.setValue("application/json", forHTTPHeaderField: "Accept")
    guard
      let (data, _) = try? await URLSession.shared.data(for: request),
      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
      let raw = json["items"] as? [[String: Any]]
    else {
      return []
    }

    var items: [NewsItem] = []
    for post in raw.prefix(3) {
      guard let id = post["id"] as? Int else { continue }
      let title = (post["title"] as? String) ?? ""
      let date = (post["date"] as? String) ?? ""
      var image: UIImage?
      if let thumb = post["thumbnail"] as? [String: Any],
        let urlString = thumb["url"] as? String,
        let url = URL(string: urlString),
        let (imgData, _) = try? await URLSession.shared.data(from: url)
      {
        image = downscaled(imgData, maxSide: 300)
      }
      items.append(NewsItem(id: id, title: title, time: timeOf(date), image: image))
    }
    return items
  }

  /// "2026-12-02T10:40:52+05:00" → "10:40"
  private func timeOf(_ iso: String) -> String {
    guard let t = iso.split(separator: "T").last else { return "" }
    return String(t.prefix(5))
  }

  /// Widgets have a tight memory limit — keep pictures small.
  private func downscaled(_ data: Data, maxSide: CGFloat) -> UIImage? {
    guard let image = UIImage(data: data) else { return nil }
    let scale = min(1, maxSide / max(image.size.width, image.size.height))
    let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
    return UIGraphicsImageRenderer(size: size).image { _ in
      image.draw(in: CGRect(origin: .zero, size: size))
    }
  }
}

struct NewsWidgetView: View {
  @Environment(\.widgetFamily) var family
  @Environment(\.colorScheme) var scheme
  let entry: NewsEntry

  var body: some View {
    Group {
      if entry.items.isEmpty {
        empty
      } else if family == .systemSmall {
        small(entry.items[0])
      } else {
        medium
      }
    }
    .modifier(WidgetBackground(color: scheme == .dark ? Color(red: 0.09, green: 0.12, blue: 0.19) : .white))
  }

  private var empty: some View {
    VStack(alignment: .leading, spacing: 6) {
      Text("Хризотил КМ").font(.headline).foregroundColor(brandBlue)
      Text("Нет соединения. Новости появятся, когда будет интернет.")
        .font(.caption).foregroundColor(.secondary)
    }
  }

  private func small(_ item: NewsItem) -> some View {
    VStack(alignment: .leading, spacing: 6) {
      if let image = item.image {
        Image(uiImage: image)
          .resizable()
          .scaledToFill()
          .frame(maxWidth: .infinity, maxHeight: 70)
          .clipped()
          .cornerRadius(10)
      }
      Text(item.title)
        .font(.system(size: 13, weight: .bold))
        .lineLimit(item.image == nil ? 5 : 3)
        .foregroundColor(.primary)
      Spacer(minLength: 0)
      Text(item.time).font(.caption2).foregroundColor(.secondary)
    }
    .widgetURL(item.url)
  }

  private var medium: some View {
    VStack(alignment: .leading, spacing: 6) {
      HStack {
        Text("Хризотил КМ")
          .font(.system(size: 13, weight: .heavy))
          .foregroundColor(scheme == .dark ? Color(red: 0.55, green: 0.75, blue: 0.86) : brandBlue)
        Spacer()
        Text("обновлено \(entry.items.first?.time ?? "")")
          .font(.caption2).foregroundColor(.secondary)
      }
      ForEach(Array(entry.items.prefix(3).enumerated()), id: \.offset) { _, item in
        Link(destination: item.url) {
          HStack(spacing: 8) {
            if let image = item.image {
              Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 44, height: 33)
                .clipped()
                .cornerRadius(6)
            }
            Text(item.title)
              .font(.system(size: 12, weight: .semibold))
              .lineLimit(2)
              .foregroundColor(.primary)
            Spacer(minLength: 0)
          }
        }
      }
    }
  }
}

/// iOS 17 requires containerBackground; older systems use a plain background.
struct WidgetBackground: ViewModifier {
  let color: Color

  func body(content: Content) -> some View {
    if #available(iOSApplicationExtension 17.0, *) {
      content.containerBackground(color, for: .widget)
    } else {
      content.padding().background(color)
    }
  }
}

@main
struct NewsWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "NewsWidget", provider: NewsProvider()) { entry in
      NewsWidgetView(entry: entry)
    }
    .configurationDisplayName("Новости Хризотил КМ")
    .description("Свежие новости Житикары и региона.")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}
