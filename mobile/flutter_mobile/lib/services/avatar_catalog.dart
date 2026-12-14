class AvatarCatalog {
  static const femaleOutfits = <String, String>{
    'casual': 'Everyday Casual',
    'elegant': 'Soft Elegance',
    'sporty': 'Sporty Comfort',
    'summer': 'Summer Look',
    'winter': 'Winter Chic',
    'formal': 'Smart Casual',
  };

  static const maleOutfits = <String, String>{
    'casual': 'Everyday Casual',
    'elegant': 'Classic Style',
    'sporty': 'Sporty Comfort',
    'summer': 'Summer Look',
    'winter': 'Winter Style',
    'formal': 'Formal Style',
  };

  static const bodySizes = [
    'Slim', 'Medium', 'Full',
  ];

  static const heights = [
    'Short', 'Medium', 'Tall',
  ];

  static const hairLengths = [
    'Short', 'Medium', 'Long',
  ];

  static const hairColors = <String, String>{
    'Black': '#242020',
    'Dark brown': '#39251D',
    'Light brown': '#795548',
    'Blonde': '#D4A65A',
    'Auburn': '#A13D2D',
  };

  static const skinTones = [
    '#FFE4CC', '#F5C9A9', '#E8B894',
    '#C58C63', '#925B3C', '#603B2A',
  ];

  static const outfitColors = [
    '#F5F0E8', '#29272D', '#AC8AD7',
    '#DCA4AF', '#8FA5BB', '#B59A78',
  ];

  static const makeup = [
    'None', 'Natural', 'Soft', 'Bold',
  ];

  static const femaleAccessories = [
    'None', 'Handbag', 'Earrings',
    'Glasses', 'Sunglasses', 'Scarf', 'Hat',
  ];

  static const maleAccessories = [
    'None', 'Watch', 'Backpack',
    'Glasses', 'Sunglasses', 'Scarf', 'Hat',
  ];

  static Map<String, String> outfits(String gender) {
    return gender == 'Male' ? maleOutfits : femaleOutfits;
  }

  static List<String> accessories(String gender) {
    return gender == 'Male'
        ? maleAccessories
        : femaleAccessories;
  }
}