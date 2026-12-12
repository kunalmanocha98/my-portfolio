/// Firestore document locations, one per page section.
typedef DocPath = ({String collection, String document});

abstract final class FirebasePaths {
  static const DocPath personal = (collection: 'Profile', document: 'Personal');
  static const DocPath contact = (collection: 'Profile', document: 'Contact');
  static const DocPath techStack =
      (collection: 'TechStack', document: 'techStack');
  static const DocPath projects =
      (collection: 'Projects', document: 'companyProjects');
  static const DocPath experience =
      (collection: 'Experience', document: 'relevantExperience');
  static const DocPath education =
      (collection: 'Education', document: 'educationalDetails');

  /// Firebase Storage folder that holds the CV.
  static const String cvFolder = 'CV';
}
