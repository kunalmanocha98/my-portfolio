import 'package:portfolio/core/data/json_reader.dart';

class ContactResponse {
  const ContactResponse({required this.email, required this.socialLinks});

  factory ContactResponse.fromJson(Json json) => ContactResponse(
        email: readString(json, 'email'),
        socialLinks: readList(json, 'socialLinks', SocialLinks.fromJson),
      );

  final String email;
  final List<SocialLinks> socialLinks;
}

class SocialLinks {
  const SocialLinks({required this.name, required this.socialLinkUrl});

  factory SocialLinks.fromJson(Json json) => SocialLinks(
        name: readString(json, 'name'),
        socialLinkUrl: readString(json, 'socialLinkUrl'),
      );

  final String name;
  final String socialLinkUrl;
}
